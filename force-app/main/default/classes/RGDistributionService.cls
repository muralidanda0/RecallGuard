// Cross-record capacity guard. Deliberate system-mode integrity query:
// shipments owned by other users must count, but no records are disclosed.
public without sharing class RGDistributionService {
    private static Boolean confirmed(Batch_Distribution__c row) {
        return row != null && row.Distribution_Status__c != null &&
            row.Distribution_Status__c != 'Pending' && row.Distribution_Status__c != 'Cancelled';
    }
    public static void validateCapacity(List<Batch_Distribution__c> rows,
            Map<Id, Batch_Distribution__c> prior) {
        Map<Id, Decimal> additions = new Map<Id, Decimal>();
        Map<Id, List<Batch_Distribution__c>> candidates = new Map<Id, List<Batch_Distribution__c>>();
        for (Batch_Distribution__c row : rows) {
            Batch_Distribution__c oldRow = prior == null ? null : prior.get(row.Id);
            // Existing validation rules protect confirmed quantities and relationships.
            // Only count new commitments; never rely on invalid reductions in this transaction.
            if (!confirmed(row) || confirmed(oldRow) || row.Product_Batch__c == null ||
                    row.Distributed_Quantity__c == null || row.Distributed_Quantity__c <= 0) continue;
            Id batchId = row.Product_Batch__c;
            if (!additions.containsKey(batchId)) {
                additions.put(batchId, 0);
                candidates.put(batchId, new List<Batch_Distribution__c>());
            }
            additions.put(batchId, additions.get(batchId) + row.Distributed_Quantity__c);
            candidates.get(batchId).add(row);
        }
        if (additions.isEmpty()) return;
        Set<Id> batchIds = additions.keySet();
        // Serialize concurrent commitments against the same batch.
        List<Product_Batch__c> batches = [SELECT Id, Manufactured_Quantity__c, Distributed_Quantity__c
            FROM Product_Batch__c WHERE Id IN :batchIds FOR UPDATE];
        Map<Id, Decimal> committed = new Map<Id, Decimal>();
        for (AggregateResult ar : [SELECT Product_Batch__c, SUM(Distributed_Quantity__c) qty
            FROM Batch_Distribution__c WHERE Product_Batch__c IN :batchIds
            AND Distribution_Status__c NOT IN ('Pending','Cancelled') GROUP BY Product_Batch__c]) {
            committed.put((Id)ar.get('Product_Batch__c'), (Decimal)ar.get('qty'));
        }
        for (Product_Batch__c batch : batches) {
            Decimal childTotal = committed.containsKey(batch.Id) ? committed.get(batch.Id) : 0;
            Decimal storedTotal = batch.Distributed_Quantity__c == null ? 0 : batch.Distributed_Quantity__c;
            // A higher legacy counter is an unresolved commitment, not free capacity.
            // Fail closed rather than repeatedly allocating against a stale manual counter.
            if (storedTotal > childTotal) {
                for (Batch_Distribution__c row : candidates.get(batch.Id)) {
                    row.addError('RecallGuard: Reconcile the stored distributed quantity with confirmed shipments before dispatch.');
                }
                continue;
            }
            if (batch.Manufactured_Quantity__c == null ||
                childTotal + additions.get(batch.Id) > batch.Manufactured_Quantity__c) {
                for (Batch_Distribution__c row : candidates.get(batch.Id)) {
                    row.addError('RecallGuard: Combined confirmed distribution exceeds the manufactured batch quantity.');
                }
            }
        }
    }
}
public with sharing class RGRecallService {
    public class RecallScopeException extends Exception {}
    public static List<Recall_Item__c> generate(Id recallId, Set<Id> batchIds) {
        if (recallId == null || batchIds == null || batchIds.isEmpty() || batchIds.size() > 200 || batchIds.contains(null))
            throw new RecallScopeException('Select one recall and 1 to 200 complete batches.');
        List<Product_Recall__c> parents = [SELECT Id, Product__c, Recall_Status__c, Approval_Status__c,
            Recall_Type__c, Target_Completion_Date__c FROM Product_Recall__c WHERE Id=:recallId WITH USER_MODE FOR UPDATE];
        if (parents.isEmpty()) throw new RecallScopeException('Recall is unavailable.');
        Product_Recall__c parent = parents[0];
        if (parent.Recall_Status__c != 'Draft' || parent.Approval_Status__c != 'Not Submitted' || parent.Product__c == null)
            throw new RecallScopeException('Generate items only for a product-linked, unsubmitted draft recall.');
        if (parent.Recall_Type__c != 'Full Batch Recall' && parent.Recall_Type__c != 'Multiple Batch Recall')
            throw new RecallScopeException('Only explicitly selected full batches are supported.');
        if (parent.Recall_Type__c == 'Full Batch Recall' && batchIds.size() != 1)
            throw new RecallScopeException('A full batch recall requires exactly one batch.');
        List<Recall_Item__c> existing = [SELECT Id, Product_Batch__c FROM Recall_Item__c
            WHERE Product_Recall__c=:recallId WITH USER_MODE];
        IntegrityCounts integrity = new IntegrityCounts();
        if (existing.size() != integrity.itemCount(recallId))
            throw new RecallScopeException('Complete recall item access is required to generate items safely.');
        Set<Id> seen = new Set<Id>();
        for (Recall_Item__c row:existing) {
            if (seen.contains(row.Product_Batch__c)) throw new RecallScopeException('Existing duplicate items require reconciliation.');
            if (parent.Recall_Type__c == 'Full Batch Recall' && !batchIds.contains(row.Product_Batch__c))
                throw new RecallScopeException('This recall already includes a different batch.');
            seen.add(row.Product_Batch__c);
        }
        List<Product_Batch__c> batches = [SELECT Id, Product__c, Manufactured_Quantity__c, Distributed_Quantity__c,
            Product__r.Unit_Manufacturing_Cost__c FROM Product_Batch__c WHERE Id IN :batchIds WITH USER_MODE FOR UPDATE];
        if (batches.size() != batchIds.size()) throw new RecallScopeException('One or more selected batches are unavailable.');
        Map<Id,Decimal> shipped = new Map<Id,Decimal>();
        Integer visibleShipments = 0;
        for (AggregateResult ar:[SELECT Product_Batch__c, SUM(Distributed_Quantity__c) qty, COUNT(Id) n
            FROM Batch_Distribution__c WHERE Product_Batch__c IN :batchIds AND Distribution_Status__c NOT IN ('Pending','Cancelled')
            WITH USER_MODE GROUP BY Product_Batch__c]) {
            shipped.put((Id)ar.get('Product_Batch__c'),(Decimal)ar.get('qty'));
            visibleShipments += (Integer)ar.get('n');
        }
        if (visibleShipments != integrity.shipmentCount(batchIds))
            throw new RecallScopeException('Complete shipment access is required to generate items safely.');
        List<Recall_Item__c> result = new List<Recall_Item__c>();
        for (Product_Batch__c b:batches) {
            if (b.Product__c != parent.Product__c) throw new RecallScopeException('Selected batch does not match the recall product.');
            if (seen.contains(b.Id)) continue;
            Decimal target = shipped.containsKey(b.Id) ? shipped.get(b.Id) : 0;
            if (b.Manufactured_Quantity__c == null || b.Manufactured_Quantity__c <= 0 || target > b.Manufactured_Quantity__c ||
                (b.Distributed_Quantity__c != null && b.Distributed_Quantity__c > target) || b.Product__r.Unit_Manufacturing_Cost__c == null)
                throw new RecallScopeException('Reconcile batch quantities and manufacturing cost before generation.');
            result.add(new Recall_Item__c(Product_Recall__c=recallId,Product_Batch__c=b.Id,
                Affected_Quantity__c=b.Manufactured_Quantity__c,Target_Recovery_Quantity__c=target,
                Recovered_Quantity__c=0,Quarantined_Quantity__c=0,Disposed_Quantity__c=0,
                Unit_Manufacturing_Cost__c=b.Product__r.Unit_Manufacturing_Cost__c,
                Recall_Item_Status__c='Pending',Recovery_Deadline__c=parent.Target_Completion_Date__c));
        }
        if (!result.isEmpty()) insert as user result;
        return result;
    }
    // System-mode counts only detect incomplete visibility; no hidden records are returned.
    private without sharing class IntegrityCounts {
        public Integer itemCount(Id recallId) {
            return [SELECT COUNT() FROM Recall_Item__c WHERE Product_Recall__c=:recallId WITH SYSTEM_MODE];
        }
        public Integer shipmentCount(Set<Id> batchIds) {
            return [SELECT COUNT() FROM Batch_Distribution__c WHERE Product_Batch__c IN :batchIds
                AND Distribution_Status__c NOT IN ('Pending','Cancelled') WITH SYSTEM_MODE];
        }
    }
}
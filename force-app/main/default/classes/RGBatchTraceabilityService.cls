// Read-only; respects sharing and CRUD/FLS. No approval or notification actions.
public with sharing class RGBatchTraceabilityService {
    public static List<Batch_Distribution__c> trace(Set<Id> batchIds) {
        if (batchIds == null || batchIds.isEmpty()) return new List<Batch_Distribution__c>();
        return [SELECT Id, Name, Product_Batch__c, Product_Batch__r.Batch_Number__c,
            Distributor__c, Distributor__r.Name, Distribution_Contact__c,
            Distribution_Status__c, Distributed_Quantity__c, Recovered_Quantity__c,
            Outstanding_Quantity__c FROM Batch_Distribution__c
            WHERE Product_Batch__c IN :batchIds AND Distribution_Status__c NOT IN ('Pending','Cancelled')
            WITH USER_MODE ORDER BY Product_Batch__c, Id LIMIT 2000];
    }
}
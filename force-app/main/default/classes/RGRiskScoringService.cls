// Advisory risk assessment, not an override of existing authorized risk fields.
public with sharing class RGRiskScoringService {
    private static final Map<String, Integer> LEVELS = new Map<String,Integer>{
        'Not Assessed'=>0, 'Low'=>1, 'Medium'=>2, 'High'=>3, 'Critical'=>4};
    public static String higher(String first, String second) {
        Integer a = LEVELS.containsKey(first) ? LEVELS.get(first) : 0;
        Integer b = LEVELS.containsKey(second) ? LEVELS.get(second) : 0;
        if (b > a) return second;
        return LEVELS.containsKey(first) ? first : 'Not Assessed';
    }
    public static Map<Id,String> assess(Set<Id> batchIds) {
        Map<Id,String> result = new Map<Id,String>();
        if (batchIds == null || batchIds.isEmpty()) return result;
        for (Product_Batch__c b : [SELECT Id, Batch_Risk_Level__c FROM Product_Batch__c
            WHERE Id IN :batchIds WITH USER_MODE]) result.put(b.Id, higher(b.Batch_Risk_Level__c, null));
        if (result.isEmpty()) return result;
        Set<Id> visibleIds = result.keySet();
        for (Case c : [SELECT Product_Batch__c, Complaint_Risk_Level__c FROM Case
            WHERE Product_Batch__c IN :visibleIds AND IsClosed = false WITH USER_MODE]) {
            result.put(c.Product_Batch__c, higher(result.get(c.Product_Batch__c), c.Complaint_Risk_Level__c));
        }
        for (Quality_Investigation__c q : [SELECT Product_Batch__c, Investigation_Risk_Level__c
            FROM Quality_Investigation__c WHERE Product_Batch__c IN :visibleIds
            AND Investigation_Status__c != 'Cancelled' WITH USER_MODE]) {
            result.put(q.Product_Batch__c, higher(result.get(q.Product_Batch__c), q.Investigation_Risk_Level__c));
        }
        return result;
    }
}
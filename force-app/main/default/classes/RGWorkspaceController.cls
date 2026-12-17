public with sharing class RGWorkspaceController {
    @AuraEnabled public static String trace(Id batchId) {
        if(batchId==null) throw new AuraHandledException('Select a product batch.');
        Product_Batch__c b=[SELECT Id,Name,Batch_Number__c,Manufactured_Quantity__c,Batch_Status__c FROM Product_Batch__c WHERE Id=:batchId WITH USER_MODE];
        List<Batch_Distribution__c> rows=RGBatchTraceabilityService.trace(new Set<Id>{b.Id});
        return JSON.serialize(new Map<String,Object>{'batch'=>b,'risk'=>RGRiskScoringService.assess(new Set<Id>{b.Id}).get(b.Id),'rows'=>rows,'limitReached'=>rows.size()==2000});
    }
    @AuraEnabled public static String recallDetails(Id recallId) {
        if(recallId==null) throw new AuraHandledException('Select a product recall.');
        Product_Recall__c r=[SELECT Id,Name,Recall_Title__c,Product__c,Recall_Type__c,Recall_Status__c,Approval_Status__c FROM Product_Recall__c WHERE Id=:recallId WITH USER_MODE];
        List<Recall_Item__c> rows=[SELECT Id,Name,Product_Batch__c,Product_Batch__r.Batch_Number__c,Affected_Quantity__c,Target_Recovery_Quantity__c,Recovered_Quantity__c,Recall_Item_Status__c FROM Recall_Item__c WHERE Product_Recall__c=:recallId WITH USER_MODE ORDER BY Name LIMIT 2000];
        return JSON.serialize(new Map<String,Object>{'recall'=>r,'rows'=>rows,'limitReached'=>rows.size()==2000});
    }
    @AuraEnabled public static String recovery(Id recallId) {
        if(recallId==null) throw new AuraHandledException('Select a product recall.');
        return JSON.serialize(RGRecoveryService.summarize(recallId));
    }
}
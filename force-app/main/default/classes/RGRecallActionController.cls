public with sharing class RGRecallActionController {
    @AuraEnabled public static Integer generate(Id recallId,Id batchId) {
        if(!FeatureManagement.checkPermission('RG_Auth_Recall_Operations')) throw new AuraHandledException('Recall operations authorization is required.');
        if(recallId==null || batchId==null) throw new AuraHandledException('Select a recall and batch.');
        try { return RGRecallService.generate(recallId,new Set<Id>{batchId}).size(); }
        catch(RGRecallService.RecallScopeException e) { throw new AuraHandledException(e.getMessage()); }
    }
}
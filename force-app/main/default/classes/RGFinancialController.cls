public with sharing class RGFinancialController {
    @AuraEnabled public static String summarize(Id recallId) {
        if(recallId==null) throw new AuraHandledException('Select a product recall.');
        return JSON.serialize(RGFinancialService.summarize(recallId));
    }
}
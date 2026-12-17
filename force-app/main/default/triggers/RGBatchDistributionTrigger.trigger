trigger RGBatchDistributionTrigger on Batch_Distribution__c (before insert, before update) {
    RGTriggerHandler.beforeDistribution(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
}
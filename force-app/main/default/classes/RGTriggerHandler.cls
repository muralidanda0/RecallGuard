public class RGTriggerHandler {
    public static void beforeDistribution(List<Batch_Distribution__c> rows,
            Map<Id,Batch_Distribution__c> prior) {
        RGDistributionService.validateCapacity(rows, prior);
    }
}
@IsTest
private class RGCoreTest {
    @TestSetup static void setup() {
        Account manufacturer=RGTestDataFactory.partner('Manufacturer','Manufacturer_Supplier','M');
        RGTestDataFactory.partner('Distributor','Distributor','D');
        RGTestDataFactory.batch(manufacturer.Id,250);
    }
    private static Id batchId() { return [SELECT Id FROM Product_Batch__c LIMIT 1].Id; }
    private static Id distributorId() { return [SELECT Id FROM Account WHERE Partner_Type__c='Distributor' LIMIT 1].Id; }
    @IsTest static void positiveBulkAndOverflow() {
        Id b=batchId(), d=distributorId();
        List<Batch_Distribution__c> rows=new List<Batch_Distribution__c>();
        for (Integer i=0;i<200;i++) rows.add(RGTestDataFactory.shipment(b,d,1,'Dispatched'));
        Test.startTest();
        insert rows;
        insert RGTestDataFactory.shipment(b,d,50,'Dispatched');
        Database.SaveResult blocked=Database.insert(RGTestDataFactory.shipment(b,d,1,'Dispatched'),false);
        Test.stopTest();
        System.assertEquals(false,blocked.isSuccess());
        System.assert(blocked.getErrors()[0].getMessage().contains('Combined confirmed distribution'));
        System.assertEquals(201,[SELECT COUNT() FROM Batch_Distribution__c WHERE Product_Batch__c=:b]);
    }
    @IsTest static void pendingTransitionAndCombinedOverflow() {
        Id b=batchId(), d=distributorId();
        Batch_Distribution__c pending=RGTestDataFactory.shipment(b,d,200,'Pending');
        insert pending;
        insert RGTestDataFactory.shipment(b,d,100,'Dispatched');
        pending.Distribution_Status__c='Dispatched';
        Database.SaveResult denied=Database.update(pending,false);
        System.assertEquals(false,denied.isSuccess());
        System.assert(denied.getErrors()[0].getMessage().contains('Combined confirmed distribution'));
        List<Batch_Distribution__c> tooMany=new List<Batch_Distribution__c>{
            RGTestDataFactory.shipment(b,d,100,'Dispatched'),RGTestDataFactory.shipment(b,d,60,'Dispatched')};
        List<Database.SaveResult> outcomes=Database.insert(tooMany,false);
        System.assertEquals(false,outcomes[0].isSuccess());
        System.assertEquals(false,outcomes[1].isSuccess());
    }
    @IsTest static void existingUnsafeRulePreserved() {
        Id b=batchId(), d=distributorId();
        update new Product_Batch__c(Id=b,Distribution_Blocked__c=true,Block_Reason__c='Test restriction');
        Database.SaveResult denied=Database.insert(RGTestDataFactory.shipment(b,d,1,'Dispatched'),false);
        System.assertEquals(false,denied.isSuccess());
        System.assertEquals(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,denied.getErrors()[0].getStatusCode());
    }
    @IsTest static void traceAndRisk() {
        Id b=batchId(), d=distributorId();
        insert new List<Batch_Distribution__c>{RGTestDataFactory.shipment(b,d,20,'Dispatched'),
            RGTestDataFactory.shipment(b,d,5,'Pending')};
        Test.startTest();
        List<Batch_Distribution__c> traced=RGBatchTraceabilityService.trace(new Set<Id>{b});
        Map<Id,String> risk=RGRiskScoringService.assess(new Set<Id>{b});
        Test.stopTest();
        System.assertEquals(1,traced.size());
        System.assertEquals(20,traced[0].Distributed_Quantity__c);
        System.assertEquals('Low',risk.get(b));
        System.assertEquals('Critical',RGRiskScoringService.higher('Medium','Critical'));
        System.assertEquals('High',RGRiskScoringService.higher('High','Low'));
        System.assertEquals('Not Assessed',RGRiskScoringService.higher(null,null));
        System.assertEquals(0,RGBatchTraceabilityService.trace(new Set<Id>()).size());
        System.assertEquals(0,RGRiskScoringService.assess(new Set<Id>()).size());
    }
    @IsTest static void legacyCounterLowerBound() {
        Id b=batchId(), d=distributorId();
        update new Product_Batch__c(Id=b,Distributed_Quantity__c=245);
        Database.SaveResult denied=Database.insert(RGTestDataFactory.shipment(b,d,6,'Dispatched'),false);
        System.assertEquals(false,denied.isSuccess());
        System.assert(denied.getErrors()[0].getMessage().contains('Reconcile the stored distributed quantity'));
    }
}
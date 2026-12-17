@IsTest private class RGAdvancedTest {
    @TestSetup static void setup() {
        Account m=RGTestDataFactory.partner('Manufacturer','Manufacturer_Supplier','M');
        Account d=RGTestDataFactory.partner('Distributor','Distributor','D');
        Product_Batch__c b=RGTestDataFactory.batch(m.Id,250);
        insert RGTestDataFactory.shipment(b.Id,d.Id,20,'Dispatched');
        insert new Product_Recall__c(Recall_Title__c='RG Advanced Test',Product__c=b.Product__c,
            Recall_Type__c='Full Batch Recall',Recall_Classification__c='Pending Assessment',Recall_Status__c='Draft',
            Approval_Status__c='Not Submitted',Regulatory_Notification_Status__c='Not Assessed',
            Initiation_Date__c=Date.today(),Target_Completion_Date__c=Date.today().addDays(10),
            Total_Affected_Quantity__c=250,Target_Recovery_Quantity__c=20,Total_Recovered_Quantity__c=0,
            Quarantined_Quantity__c=0,Actual_Recall_Cost__c=0,Estimated_Financial_Exposure__c=0);
    }
    private static Id recallId(){ return [SELECT Id FROM Product_Recall__c LIMIT 1].Id; }
    private static Id batchId(){ return [SELECT Id FROM Product_Batch__c LIMIT 1].Id; }
    @IsTest static void generationAndRepeat() {
        Id r=recallId(), b=batchId();
        Test.startTest();
        List<Recall_Item__c> created=RGRecallService.generate(r,new Set<Id>{b});
        List<Recall_Item__c> repeated=RGRecallService.generate(r,new Set<Id>{b});
        Test.stopTest();
        System.assertEquals(1,created.size()); System.assertEquals(0,repeated.size());
        System.assertEquals(250,created[0].Affected_Quantity__c); System.assertEquals(20,created[0].Target_Recovery_Quantity__c);
        System.assertEquals(1,[SELECT COUNT() FROM Recall_Item__c WHERE Product_Recall__c=:r]);
    }
    @IsTest static void rejectsInvalidSelection() {
        Boolean failed=false;
        try { RGRecallService.generate(recallId(),new Set<Id>()); } catch(RGRecallService.RecallScopeException e){failed=true;}
        System.assert(failed);
        failed=false;
        update new Product_Recall__c(Id=recallId(),Recall_Type__c='Partial Batch Recall');
        try { RGRecallService.generate(recallId(),new Set<Id>{batchId()}); } catch(RGRecallService.RecallScopeException e){failed=true;}
        System.assert(failed);
        System.assertEquals(0,[SELECT COUNT() FROM Recall_Item__c]);
    }
    @IsTest static void recoveryAndFinancialReconciliation() {
        Id r=recallId(), b=batchId();
        RGRecallService.generate(r,new Set<Id>{b});
        Id shipment=[SELECT Id FROM Batch_Distribution__c LIMIT 1].Id;
        Product_Recovery__c rec=new Product_Recovery__c(Recall_Item__c=r,Batch_Distribution__c=shipment,
            Expected_Recovery_Quantity__c=10,Received_Quantity__c=0,Verified_Quantity__c=0,Disposed_Quantity__c=0,
            Recovery_Status__c='Requested',Verification_Status__c='Pending',Product_Condition__c='Not Inspected',
            Disposition_Method__c='Pending Decision',Recovery_Request_Date__c=Date.today());
        insert rec;
        insert new Recall_Expense__c(Product_Recall__c=r,Expense_Title__c='RG Test Draft Expense',Expense_Category__c='Transportation',
            Expense_Date__c=Date.today(),Expense_Status__c='Draft',Approval_Status__c='Not Submitted',
            Expense_Amount__c=100,Tax_Amount__c=10,Paid_Amount__c=0,Payment_Method__c='Bank Transfer');
        Test.startTest();
        RGRecoveryService.RecoverySummary rs=RGRecoveryService.summarize(r);
        RGFinancialService.FinancialSummary fs=RGFinancialService.summarize(r);
        Test.stopTest();
        System.assertEquals(250,rs.affected); System.assertEquals(20,rs.target); System.assertEquals(10,rs.expected);
        System.assertEquals(20,rs.outstanding); System.assertEquals(0,rs.verified); System.assertEquals(false,rs.reconciliationRequired);
        System.assertEquals(0,fs.approvedTotal); System.assertEquals(0,fs.disbursed);
        RGFinancialService.FinancialSummary arithmetic=RGFinancialService.calculate(100,50,20,10,150);
        System.assertEquals(150,arithmetic.approvedTotal); System.assertEquals(30,arithmetic.disbursed);
        System.assertEquals(120,arithmetic.outstanding); System.assertEquals(false,arithmetic.reconciliationRequired);
    }
    @IsTest static void queueableGeneration() {
        Id r=recallId(),b=batchId();
        Test.startTest(); Id job=System.enqueueJob(new RGRecallProcessingQueueable(r,new Set<Id>{b})); Test.stopTest();
        System.assertNotEquals(null,job); System.assertEquals(1,[SELECT COUNT() FROM Recall_Item__c WHERE Product_Recall__c=:r]);
    }
    @IsTest static void batchGeneration() {
        Id r=recallId(), b=batchId();
        Test.startTest(); Id job=RGRecallGenerationBatch.submit(new Map<Id,Set<Id>>{r=>new Set<Id>{b}}); Test.stopTest();
        System.assertNotEquals(null,job); System.assertEquals(1,[SELECT COUNT() FROM Recall_Item__c WHERE Product_Recall__c=:r]);
    }
}
@IsTest private class RGLwcControllerTest {
    @TestSetup static void setup(){
        Account m=RGTestDataFactory.partner('Manufacturer','Manufacturer_Supplier','M');
        Account d=RGTestDataFactory.partner('Distributor','Distributor','D');
        Product_Batch__c b=RGTestDataFactory.batch(m.Id,250);
        insert RGTestDataFactory.shipment(b.Id,d.Id,20,'Dispatched');
        insert new Product_Recall__c(Recall_Title__c='RG LWC Test',Product__c=b.Product__c,
            Recall_Type__c='Full Batch Recall',Recall_Classification__c='Pending Assessment',Recall_Status__c='Draft',
            Approval_Status__c='Not Submitted',Regulatory_Notification_Status__c='Not Assessed',
            Initiation_Date__c=Date.today(),Target_Completion_Date__c=Date.today().addDays(10),
            Total_Affected_Quantity__c=250,Target_Recovery_Quantity__c=20,Total_Recovered_Quantity__c=0,
            Quarantined_Quantity__c=0,Actual_Recall_Cost__c=0,Estimated_Financial_Exposure__c=0);
    }
    @IsTest static void reads(){
        Id b=[SELECT Id FROM Product_Batch__c LIMIT 1].Id;
        Id r=[SELECT Id FROM Product_Recall__c LIMIT 1].Id;
        Test.startTest();
        Map<String,Object> trace=(Map<String,Object>)JSON.deserializeUntyped(RGWorkspaceController.trace(b));
        Map<String,Object> recall=(Map<String,Object>)JSON.deserializeUntyped(RGWorkspaceController.recallDetails(r));
        Map<String,Object> recovery=(Map<String,Object>)JSON.deserializeUntyped(RGWorkspaceController.recovery(r));
        Map<String,Object> finance=(Map<String,Object>)JSON.deserializeUntyped(RGFinancialController.summarize(r));
        Test.stopTest();
        System.assertEquals(1,((List<Object>)trace.get('rows')).size());
        System.assertEquals(0,((List<Object>)recall.get('rows')).size());
        System.assertEquals(Decimal.valueOf('0'),Decimal.valueOf(String.valueOf(recovery.get('verified'))));
        System.assertEquals(Decimal.valueOf('0'),Decimal.valueOf(String.valueOf(finance.get('approvedTotal'))));
    }
    @IsTest static void invalidInputs(){
        Integer caught=0;
        try{RGWorkspaceController.trace(null);}catch(AuraHandledException e){caught++;}
        try{RGWorkspaceController.recallDetails(null);}catch(AuraHandledException e){caught++;}
        try{RGWorkspaceController.recovery(null);}catch(AuraHandledException e){caught++;}
        try{RGFinancialController.summarize(null);}catch(AuraHandledException e){caught++;}
        try{RGRecallActionController.generate(null,null);}catch(AuraHandledException e){caught++;}
        System.assertEquals(5,caught);
    }
    @IsTest static void authorizedGeneration(){
        Id b=[SELECT Id FROM Product_Batch__c LIMIT 1].Id;
        Id r=[SELECT Id FROM Product_Recall__c LIMIT 1].Id;
        Id currentUserId=UserInfo.getUserId();
        User u=[SELECT Id FROM User WHERE Id=:currentUserId];
        PermissionSet p=[SELECT Id FROM PermissionSet WHERE Name='RecallGuard_Auth_Recall_Operations' LIMIT 1];
        System.runAs(u){
            if([SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId=:u.Id AND PermissionSetId=:p.Id]==0)
                insert new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=p.Id);
        }
        System.runAs(u){
            Test.startTest();
            System.assertEquals(1,RGRecallActionController.generate(r,b));
            System.assertEquals(0,RGRecallActionController.generate(r,b));
            Boolean rejected=false;
            try{RGRecallActionController.generate(b,b);}catch(AuraHandledException e){rejected=true;}
            System.assert(rejected);
            Test.stopTest();
        }
        System.assertEquals(1,[SELECT COUNT() FROM Recall_Item__c WHERE Product_Recall__c=:r]);
    }
}
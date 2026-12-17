@IsTest
public class RGTestDataFactory {
    public static Account partner(String kind, String rt, String suffix) {
        Account a = new Account(Name='RG Test '+suffix,
            RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(rt).getRecordTypeId(),
            Partner_Type__c=kind, Partner_Status__c='Active', Compliance_Status__c='Compliant',
            Registration_Number__c='RGTEST-'+suffix, Emergency_Contact_Number__c='9876543210',
            Quality_Contact_Email__c='rg-'+suffix+'@example.test', Risk_Level__c='Low',
            Distribution_Restricted__c=false);
        insert a;
        return a;
    }
    public static Product_Batch__c batch(Id manufacturer, Decimal quantity) {
        Product2 p = new Product2(Name='RG Test Product', ProductCode='RG-TEST-CORE', IsActive=true,
            Manufacturer__c=manufacturer, Product_Category__c='Consumer Goods', Product_Risk_Level__c='Low',
            Product_Status__c='Active', Unit_of_Measure__c='Unit', Unit_Manufacturing_Cost__c=10,
            Quality_Specifications__c='Test specifications', Recall_Eligible__c=true,
            Batch_Tracking_Required__c=true, Storage_Conditions__c='Room Temperature');
        insert p;
        Product_Batch__c b = new Product_Batch__c(Product__c=p.Id, Batch_Number__c='RG-TEST-CORE-BATCH',
            Manufacturing_Date__c=Date.today().addDays(-10), Manufacturing_Location__c='Test plant',
            Manufactured_Quantity__c=quantity, Distributed_Quantity__c=0, Recovered_Quantity__c=0,
            Batch_Status__c='Approved', Batch_Risk_Level__c='Low', Quality_Inspection_Status__c='Passed',
            Inspection_Date__c=Date.today().addDays(-1), Distribution_Blocked__c=false,
            Expiry_Date__c=Date.today().addDays(90));
        insert b;
        return b;
    }
    public static Batch_Distribution__c shipment(Id batchId, Id distributorId, Decimal quantity, String status) {
        return new Batch_Distribution__c(Product_Batch__c=batchId, Distributor__c=distributorId,
            Distributed_Quantity__c=quantity, Recovered_Quantity__c=0, Distribution_Date__c=Date.today(),
            Distribution_Status__c=status, Recall_Notification_Status__c='Not Required',
            Unit_Distribution_Price__c=20, Shipment_Reference__c='RG-TEST-SHIP');
    }
}
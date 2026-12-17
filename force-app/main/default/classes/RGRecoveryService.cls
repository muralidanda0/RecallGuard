public with sharing class RGRecoveryService {
    public class RecoverySummary {
        public Decimal affected=0, target=0, itemRecovered=0, quarantined=0, expected=0, received=0, verified=0, disposed=0;
        public Decimal outstanding=0, recoveryPercentage=0, storedTarget=0, storedRecovered=0;
        public Boolean reconciliationRequired=false;
    }
    private static Decimal amount(AggregateResult row,String key) {
        return row.get(key)==null ? 0 : (Decimal)row.get(key);
    }
    public static RecoverySummary summarize(Id recallId) {
        Product_Recall__c parent=[SELECT Id,Target_Recovery_Quantity__c,Total_Recovered_Quantity__c
            FROM Product_Recall__c WHERE Id=:recallId WITH USER_MODE];
        RecoverySummary s=new RecoverySummary();
        AggregateResult items=[SELECT SUM(Affected_Quantity__c) affected,SUM(Target_Recovery_Quantity__c) target,
            SUM(Recovered_Quantity__c) recovered,SUM(Quarantined_Quantity__c) quarantined FROM Recall_Item__c
            WHERE Product_Recall__c=:recallId AND Recall_Item_Status__c!='Cancelled' WITH USER_MODE];
        s.affected=amount(items,'affected'); s.target=amount(items,'target');
        s.itemRecovered=amount(items,'recovered'); s.quarantined=amount(items,'quarantined');
        AggregateResult recovery=[SELECT SUM(Expected_Recovery_Quantity__c) expected,SUM(Received_Quantity__c) received,
            SUM(Disposed_Quantity__c) disposed FROM Product_Recovery__c WHERE Recall_Item__c=:recallId
            AND Recovery_Status__c!='Cancelled' WITH USER_MODE];
        s.expected=amount(recovery,'expected'); s.received=amount(recovery,'received'); s.disposed=amount(recovery,'disposed');
        AggregateResult verifiedRows=[SELECT SUM(Verified_Quantity__c) qty FROM Product_Recovery__c WHERE Recall_Item__c=:recallId
            AND Recovery_Status__c!='Cancelled' AND Verification_Status__c IN ('Verified','Partially Verified') WITH USER_MODE];
        s.verified=amount(verifiedRows,'qty');
        s.outstanding=Math.max(0,s.target-s.verified);
        s.recoveryPercentage=s.target>0 ? (100*s.verified/s.target).setScale(2) : 0;
        s.storedTarget=parent.Target_Recovery_Quantity__c; s.storedRecovered=parent.Total_Recovered_Quantity__c;
        s.reconciliationRequired=s.verified!=s.itemRecovered || s.verified!=s.storedRecovered || s.target!=s.storedTarget ||
            s.expected>s.target || s.received>s.target || s.verified>s.target;
        return s;
    }
}
public with sharing class RGFinancialService {
    public class FinancialScopeException extends Exception {}
    public class FinancialSummary {
        public Decimal compensation=0, expenses=0, settled=0, paid=0, approvedTotal=0, disbursed=0, outstanding=0, recordedActual=0;
        public Boolean reconciliationRequired=false;
    }
    private static Decimal amount(AggregateResult row,String key) {
        return row.get(key)==null ? 0 : (Decimal)row.get(key);
    }
    @TestVisible private static FinancialSummary calculate(Decimal compensation,Decimal expenses,Decimal settled,Decimal paid,Decimal recordedActual) {
        FinancialSummary s=new FinancialSummary();
        s.compensation=compensation; s.expenses=expenses; s.settled=settled; s.paid=paid;
        s.approvedTotal=compensation+expenses; s.disbursed=settled+paid; s.outstanding=s.approvedTotal-s.disbursed;
        s.recordedActual=recordedActual; s.reconciliationRequired=s.approvedTotal!=recordedActual || s.outstanding<0;
        return s;
    }
    public static FinancialSummary summarize(Id recallId) {
        if (Schema.SObjectType.Product_Recall__c.fields.getMap().containsKey('CurrencyIsoCode'))
            throw new FinancialScopeException('Multi-currency reconciliation requires a currency-specific policy.');
        Product_Recall__c parent=[SELECT Id,Actual_Recall_Cost__c FROM Product_Recall__c WHERE Id=:recallId WITH USER_MODE];
        AggregateResult comp=[SELECT SUM(Total_Compensation_Amount__c) total,SUM(Settled_Amount__c) settled FROM Compensation__c
            WHERE Product_Recovery__r.Recall_Item__c=:recallId AND Approval_Status__c='Approved'
            AND Compensation_Status__c NOT IN ('Cancelled','Rejected') WITH USER_MODE];
        AggregateResult expense=[SELECT SUM(Total_Expense_Amount__c) total,SUM(Paid_Amount__c) paid FROM Recall_Expense__c
            WHERE Product_Recall__c=:recallId AND Approval_Status__c='Approved'
            AND Expense_Status__c NOT IN ('Cancelled','Rejected') WITH USER_MODE];
        return calculate(amount(comp,'total'),amount(expense,'total'),amount(comp,'settled'),amount(expense,'paid'),parent.Actual_Recall_Cost__c);
    }
}
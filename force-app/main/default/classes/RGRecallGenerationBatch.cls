public with sharing class RGRecallGenerationBatch implements Database.Batchable<Id> {
    private Map<Id,Set<Id>> selections=new Map<Id,Set<Id>>();
    private RGRecallGenerationBatch(Map<Id,Set<Id>> requested) {
        if (requested==null || requested.isEmpty() || requested.size()>100)
            throw new RGRecallService.RecallScopeException('Select 1 to 100 draft recalls.');
        for (Id key:requested.keySet()) {
            Set<Id> values=requested.get(key);
            if (key==null || values==null || values.isEmpty() || values.size()>200 || values.contains(null))
                throw new RGRecallService.RecallScopeException('Select 1 to 200 batches per recall.');
            selections.put(key,new Set<Id>(values));
        }
    }
    public static Id submit(Map<Id,Set<Id>> requested) {
        return Database.executeBatch(new RGRecallGenerationBatch(requested),1);
    }
    public Iterable<Id> start(Database.BatchableContext context) { return new List<Id>(selections.keySet()); }
    public void execute(Database.BatchableContext context,List<Id> scope) {
        for (Id recallId:scope) RGRecallService.generate(recallId,selections.get(recallId));
    }
    public void finish(Database.BatchableContext context) {}
}
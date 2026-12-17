public with sharing class RGRecallProcessingQueueable implements Queueable {
    private Id recallId;
    private Set<Id> batchIds;
    public RGRecallProcessingQueueable(Id recallId, Set<Id> batchIds) {
        this.recallId=recallId; this.batchIds=batchIds==null ? new Set<Id>() : new Set<Id>(batchIds);
    }
    public void execute(QueueableContext context) {
        RGRecallService.generate(recallId,batchIds);
    }
}
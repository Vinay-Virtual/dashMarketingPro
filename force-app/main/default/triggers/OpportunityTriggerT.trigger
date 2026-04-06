trigger OpportunityTriggerT on Opportunity (after insert, after update, after delete, after undelete) {
    if(Trigger.isAfter && (Trigger.insert || Trigger.update || Trigger.delete || Trigger.undelete)){
        OpportunityTriggerHandlerT.handleTrigger(Trigger.new, Trigger.oldMap, Trigger.isInsert, Trigger.isUpdate, Trigger.isDelete, Trigger.isUndelete);
    }
}
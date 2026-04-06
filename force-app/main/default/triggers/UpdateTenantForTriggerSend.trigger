trigger UpdateTenantForTriggerSend on et4ae5__Automated_Send__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert){
        UpdateTenantTriggerHandlerController.updateTenantTriggerSend(Trigger.new);
    }
}
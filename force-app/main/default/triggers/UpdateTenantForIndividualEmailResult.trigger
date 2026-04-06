trigger UpdateTenantForIndividualEmailResult on et4ae5__IndividualEmailResult__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert){
        UpdateTenantTriggerHandlerController.updateTenantIndivialResult(Trigger.new);
    }
}
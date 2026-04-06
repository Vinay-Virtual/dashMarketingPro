global class UpdateOpportunityAccountIdBatch implements Database.Batchable<sObject> {
	global Database.QueryLocator start(Database.BatchableContext BC) {
        // collect the batches of records or objects to be passed to execute  
        String tenantType = 'Olympia Parking';
        String query = 'SELECT Id, AccountId, Tenant_Name__c FROM Opportunity WHERE Tenant_Name__c =: tenantType ';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Opportunity> oppList) {
        // process each batch of records 
        Account accData = [SELECT Id FROM Account WHERE Name = 'Olympia Parking User'];
        for(Opportunity opp:oppList){
            opp.AccountId = accData.Id;
        }
       update oppList;
        
    }   
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug('Done');
  }

    /* RUN
      UpdateOpportunityAccountIdBatch be = new UpdateOpportunityAccountIdBatch();
		database.executeBatch(be);
	*/
}
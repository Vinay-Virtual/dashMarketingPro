global class UpdateTransactionAccountIdBatch implements Database.Batchable<sObject> {
	global Database.QueryLocator start(Database.BatchableContext BC) {
        // collect the batches of records or objects to be passed to execute  
        String tenantType = 'Olympia Parking';
        String query = 'SELECT Id, Account_Parker__c, Tenant_Name__c FROM Mobile_Transaction2__c WHERE Tenant_Name__c =: tenantType ';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Mobile_Transaction2__c> transactionList) {
        // process each batch of records 
        Account accData = [SELECT Id FROM Account WHERE Name = 'Olympia Parking User'];
        for(Mobile_Transaction2__c trans:transactionList){
            trans.Account_Parker__c = accData.Id;
        }
       update transactionList;
        
    }   
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug('Done');
  }

    /* RUN
      UpdateTransactionAccountIdBatch be = new UpdateTransactionAccountIdBatch();
		database.executeBatch(be);
	*/
}
global class UpdateContactFromReservationBatch implements Database.Batchable<sObject> {
	global Database.QueryLocator start(Database.BatchableContext BC) {
        // collect the batches of records or objects to be passed to execute  
        // 001Hs00002zUyQcIAK
        String name = 'Zocalo';
        String query = 'SELECT Id, Name, Total_Spend_On_Transactions__c,Total_Transactions__c,Avg_Tip_Amount__c, Total_Spend_On_Reservations__c,Total_Reservations__c,Total_Spend__c,Total_Count__c,Last_Visit_Date__c,(SELECT Id, Amount_Paid__c,Date__c FROM Reservations__r ORDER BY Date__c ASC) FROM Contact WHERE AccountId IN (SELECT ID from Account WHERE Name = :name) ';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Contact> contList) {
        // process each batch of records 
        List<Contact> updateContacts = new List<Contact>();
        for(Contact con: contList){
            Contact contactsList = new Contact();
            //system.debug(con.Name);
            //system.debug(con.Reservations__r);
            Integer totalRes = (con.Reservations__r).size();
            Decimal resSum = 0;
            Date lastResDate;
            if(totalRes > 0){
               for(Reservation__c res: con.Reservations__r){
                   if(res.Amount_Paid__c != null && res.Amount_Paid__c > 0){
                   	resSum = resSum + res.Amount_Paid__c;    
                   }
                    lastResDate = res.Date__c;
                } 
                //system.debug('totalRes==>'+totalRes);
                //system.debug('transSum==>'+transSum);
                contactsList.Id = con.Id;  
                contactsList.Total_Spend_On_Reservations__c = resSum;
            	contactsList.Total_Reservations__c = totalRes;
                if(con.Total_Spend_On_Transactions__c != null && con.Total_Spend_On_Transactions__c > 0){
                	contactsList.Total_Spend__c = resSum + con.Total_Spend_On_Transactions__c;
                } else {
                    contactsList.Total_Spend__c = resSum;
                }
                if(con.Total_Transactions__c != null && con.Total_Transactions__c > 0){
                	contactsList.Total_Count__c = totalRes + con.Total_Transactions__c;
                } else {
                    contactsList.Total_Count__c = totalRes;
                }
            	
                system.debug(lastResDate +'--'+con.Last_Visit_Date__c);
                if(con.Last_Visit_Date__c == null || lastResDate > con.Last_Visit_Date__c){
                    system.debug('if');
                    contactsList.Last_Visit_Date__c = lastResDate;
                }
                updateContacts.add(contactsList);
            }
    	}
        
        UPDATE updateContacts;
        
    }   
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug('Done');
  }

    /* RUN
      UpdateContactFromReservationBatch be = new UpdateContactFromReservationBatch();
		database.executeBatch(be);
	*/
}
global class UpdateContactOlympiaCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful {
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Date todayDate = Date.newInstance(2023, 12, 28);
        Date todayDate = System.today();
        system.debug(todayDate);
        String query = 'SELECT Id, Name, Olympia_Parking__c, (SELECT Id FROM Parkit_Monthly_Subscriptions__r WHERE Tenant_Name__c = \'Olympia Parking\' LIMIT 1 ), (SELECT Id FROM Mobile_Transactions1__r WHERE Tenant_Name__c = \'Olympia Parking\' LIMIT 1) FROM Contact WHERE Olympia_Parking__c = false AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        if(conList.size()>0){
            List<Contact> updateContactList = new List<Contact>();
            for(Contact con :conList){
                Contact updateContact = new Contact();
                List<Parkit_Monthly_Subscription__c> parkitSubs = con.Parkit_Monthly_Subscriptions__r;
                List<Mobile_Transaction2__c> mobTransaction = con.Mobile_Transactions1__r;
                if(parkitSubs.size()>0 || mobTransaction.size()>0){
                    updateContact.Id = con.Id;
                    updateContact.Olympia_Parking__c = true;
                    updateContactList.add(updateContact);
                }
            }
            Set<Id> updatedContactIds = new Set<Id>();
            Database.upsertResult[] srList = Database.upsert(updateContactList, false);
            for(Database.upsertResult sr : srList){
                if (sr.isSuccess()) {
                    system.debug('sr==>'+sr);
                    updatedContactIds.add(sr.getId());
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Update Contact Olympia fields: ' + err.getFields());
                    }
                }     
            } 
            //Update Account's Olympia Parking Checkbox
            if(updatedContactIds.size()>0){
                List<Contact> conList1 = [SELECT Id, AccountId, Olympia_Parking__c FROM Contact WHERE Id IN: updatedContactIds AND AccountId IN (SELECT Id FROM Account WHERE Olympia_Parking__c = false)];
                if(conList1.size()>0){
                    List<String> accIds = new List<String>();
                    List<Account> accToUpdate = new List<Account>();
                    for(Contact con:conList1){
                        if(!accIds.contains(con.AccountId))
                        {
                            Account accData = new Account();
                            accData.Id = con.AccountId;
                            accData.Olympia_Parking__c = true;
                            accToUpdate.add(accData);
                            accIds.add(con.AccountId);
                        }
                    }
                    Database.upsertResult[] updateAcc = Database.upsert(accToUpdate, false);
                    for(Database.upsertResult sr : updateAcc){
                        if (sr.isSuccess()) {
                            system.debug('sr==>'+sr);
                        }
                        else {
                            for(Database.Error err : sr.getErrors()) {
                                System.debug('The following error has occurred.');                    
                                System.debug(err.getStatusCode() + ': ' + err.getMessage());
                                System.debug('Account fields that affected this error: ' + err.getFields());
                            }
                        }     
                    }
                }  
            }
        }
    }
    global void finish(Database.BatchableContext BC){
        system.debug('Olympia done'); 
        UpdateContactBexCheckBoxBatch be = new UpdateContactBexCheckBoxBatch();
        database.executeBatch(be);       
    }
}
/* RUN
    UpdateContactOlympiaCheckBoxBatch be = new UpdateContactOlympiaCheckBoxBatch();
    database.executeBatch(be);
*/
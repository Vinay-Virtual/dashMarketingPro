/** Update Legacy Parking Checkbox of Contact & Account,
 * If related objects have records
 */
global class UpdateContactLegacyCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful {
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Date todayDate = Date.newInstance(2023, 12, 28);
        Date todayDate = System.today();
        system.debug(todayDate);
        String query = 'SELECT Id, Name, Legacy_Parking__c, (SELECT Id FROM CHRGFYNG__Chargify_subscriptions__r  WHERE Tenant_Name__c = \'Legacy Parking\' LIMIT 1 ) FROM Contact WHERE Legacy_Parking__c = false AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        if(conList.size()>0){
            List<Contact> updateContactList = new List<Contact>();
            for(Contact con :conList){
                Contact updateContact = new Contact();
                List<CHRGFYNG__Chargify_subscription__c> chargSubs = con.CHRGFYNG__Chargify_subscriptions__r;
                if(chargSubs.size()>0){
                    updateContact.Id = con.Id;
                    updateContact.Legacy_Parking__c = true;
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
                        System.debug('Update Contact Power fields: ' + err.getFields());
                    }
                }     
            } 
            //Update Account's Legacy Parking Checkbox
            if(updatedContactIds.size()>0){
                List<Contact> conList1 = [SELECT Id, AccountId, Legacy_Parking__c FROM Contact WHERE Id IN: updatedContactIds AND AccountId IN (SELECT Id FROM Account WHERE Legacy_Parking__c = false)];
                if(conList1.size()>0){
                    List<String> accIds = new List<String>();
                    List<Account> accToUpdate = new List<Account>();
                    for(Contact con:conList1){
                        if(!accIds.contains(con.AccountId))
                        {
                            Account accData = new Account();
                            accData.Id = con.AccountId;
                            accData.Legacy_Parking__c = true;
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
        system.debug('Legacy Parking done');   
    }
}
/* RUN
    UpdateContactLegacyCheckBoxBatch be = new UpdateContactLegacyCheckBoxBatch();
    database.executeBatch(be);
*/
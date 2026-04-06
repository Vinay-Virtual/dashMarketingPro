global class UpdateContactTenantAfterParkitBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        // Date todayDate = Date.newInstance(2024, 5, 24);
        Date todayDate = System.today();
        String query = 'SELECT Id, Contact__c, Tenant_Name__c FROM Parkit_Monthly_Subscription__c WHERE Contact__r.Olympia_Parking__c = false AND Contact__c !=null AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Parkit_Monthly_Subscription__c> subsList){
        if(subsList.size()>0){
            Map<Id, List<String>> contactDetails = new Map<Id, List<String>>();
            for(Parkit_Monthly_Subscription__c ps:subsList){
                List<String> tenantData = new List<String>();
                if(contactDetails.containsKey(ps.Contact__c)){
                    tenantData = contactDetails.get(ps.Contact__c);
                    if(!tenantData.contains(ps.Tenant_Name__c)){
                        tenantData.add(ps.Tenant_Name__c);
                        contactDetails.put(ps.Contact__c, tenantData); 
                    }
                } else {
                    tenantData.add(ps.Tenant_Name__c);
                    contactDetails.put(ps.Contact__c, tenantData);    
                }         
            }
            Set<Id> contactIds = contactDetails.keySet();
            List<Contact> contactList = [SELECT Id, Olympia_Parking__c FROM Contact WHERE Id IN: contactIds];
            for(Contact conList: contactList){
                if(contactDetails.containsKey(conList.Id)){
                    List<String> tenantData = contactDetails.get(conList.Id);
                    if(!conList.Olympia_Parking__c && tenantData.contains('Olympia Parking')){
                        conList.Olympia_Parking__c = true;
                    }
                }
            }
            Set<Id> updatedContactIds = new Set<Id>();
            Database.upsertResult[] srList = Database.upsert(contactList, false);
            for(Database.upsertResult sr : srList){
                if (sr.isSuccess()) {
                    system.debug('sr==>'+sr);
                    updatedContactIds.add(sr.getId());
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Account fields that affected this error: ' + err.getFields());
                    }
                }     
            } 
            //Update Account's Olympia Parking Checkbox
            if(updatedContactIds.size()>0){
                List<Contact> conList = [SELECT Id, AccountId, Olympia_Parking__c FROM Contact WHERE Id IN: updatedContactIds AND AccountId IN (SELECT Id FROM Account WHERE Olympia_Parking__c = false)];
                if(conList.size()>0){
                    List<String> accIds = new List<String>();
                    List<Account> accToUpdate = new List<Account>();
                    for(Contact con:conList){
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
        system.debug('done');       
    }
}
/* RUN
    UpdateContactTenantAfterParkitBatch be = new UpdateContactTenantAfterParkitBatch();
    database.executeBatch(be);
*/
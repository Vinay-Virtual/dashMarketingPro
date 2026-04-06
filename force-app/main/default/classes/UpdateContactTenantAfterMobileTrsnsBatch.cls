global class UpdateContactTenantAfterMobileTrsnsBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Date todayDate = Date.newInstance(2024, 2, 15);
        Date todayDate = System.today();
        // system.debug(todayDate);
        String query = 'SELECT Id, Contact__c, Name, Tenant_Name__c,CreatedDate, Contact__r.Olympia_Parking__c, Contact__r.Power_Parking__c, Contact__r.BEX_Parking__c, Contact__r.Interstate_Parking__c, Contact__r.Legacy_Parking__c FROM Mobile_Transaction2__c WHERE (Contact__r.Olympia_Parking__c = false OR Contact__r.Power_Parking__c = false OR Contact__r.BEX_Parking__c = false OR Contact__r.Interstate_Parking__c = false OR Contact__r.Legacy_Parking__c = false) AND Contact__c != null AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Mobile_Transaction2__c> transList){
        if(transList.size()>0){
            Map<Id, List<String>> contactDetails = new Map<Id, List<String>>();
            for(Mobile_Transaction2__c ps:transList){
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
            List<Contact> contactList = [SELECT Id, Olympia_Parking__c, Power_Parking__c,BEX_Parking__c,Interstate_Parking__c, Legacy_Parking__c FROM Contact WHERE Id IN: contactIds];
            for(Contact conList: contactList){
                if(contactDetails.containsKey(conList.Id)){
                    List<String> tenantData = contactDetails.get(conList.Id);
                    if(!conList.Power_Parking__c && tenantData.contains('Power Parking')){
                        conList.Power_Parking__c = true;
                    }
                    if(!conList.Olympia_Parking__c && tenantData.contains('Olympia Parking')){
                        conList.Olympia_Parking__c = true;
                    }
                    if(!conList.BEX_Parking__c && tenantData.contains('BEX Parking')){
                        conList.BEX_Parking__c = true;
                    }
                    if(!conList.Interstate_Parking__c && tenantData.contains('Interstate Parking')){
                        conList.Interstate_Parking__c = true;
                    }
                    if(!conList.Legacy_Parking__c && tenantData.contains('Legacy Parking')){
                        conList.Legacy_Parking__c = true;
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
            //Update Account's Parking Checkbox
            if(updatedContactIds.size()>0){
                List<Contact> getContactList = [SELECT Id, AccountId, Account.Olympia_Parking__c, Account.Power_Parking__c, Account.BEX_Parking__c, Account.Interstate_Parking__c,  Account.Legacy_Parking__c, Olympia_Parking__c, Power_Parking__c,BEX_Parking__c,Interstate_Parking__c,Legacy_Parking__c FROM Contact WHERE Id IN: updatedContactIds];
                List<Account> accToUpdate = new List<Account>();
                Map<Id, List<String>> existingParkVal = new Map<Id, List<String>>();
                for(Contact conList: getContactList){
                    Boolean isUpdated = false;
                    Account accounts = new Account();
                    if(existingParkVal.containsKey(conList.AccountId)) {
                        List<String> parkVal = existingParkVal.get(conList.AccountId);
                        if(conList.Account.Power_Parking__c == false && conList.Power_Parking__c == true && !parkVal.contains('Power Parking')){
                            accounts.Power_Parking__c = true;
                            isUpdated = true;     
                            parkVal.add('Power Parking');
                            existingParkVal.put(conList.AccountId,parkVal);         
                        }
                        if(conList.Account.Olympia_Parking__c == false && conList.Olympia_Parking__c == true && !parkVal.contains('Olympia Parking')){
                            accounts.Olympia_Parking__c = true;
                            isUpdated = true;          
                            parkVal.add('Olympia Parking');
                            existingParkVal.put(conList.AccountId,parkVal);    
                        }
                        if(conList.Account.BEX_Parking__c == false && conList.BEX_Parking__c == true && !parkVal.contains('BEX Parking')){
                            accounts.BEX_Parking__c = true;
                            isUpdated = true;        
                            parkVal.add('BEX Parking');
                            existingParkVal.put(conList.AccountId,parkVal);      
                        }
                        if(conList.Account.Interstate_Parking__c == false && conList.Interstate_Parking__c == true && !parkVal.contains('Interstate Parking')){
                            accounts.Interstate_Parking__c = true;
                            isUpdated = true;      
                            parkVal.add('Interstate Parking');
                            existingParkVal.put(conList.AccountId,parkVal);        
                        }
                        if(conList.Account.Legacy_Parking__c == false && conList.Legacy_Parking__c == true && !parkVal.contains('Legacy Parking')){
                            accounts.Legacy_Parking__c = true;
                            isUpdated = true;      
                            parkVal.add('Legacy Parking');
                            existingParkVal.put(conList.AccountId,parkVal);        
                        }
                    }
                    else {
                        List<String> newparkVal = new List<String>();
                        if(conList.Account.Power_Parking__c == false && conList.Power_Parking__c == true){
                            accounts.Power_Parking__c = true;
                            isUpdated = true;         
                            newparkVal.add('Power Parking');
                            existingParkVal.put(conList.AccountId,newparkVal);     
                        }
                        if(conList.Account.Olympia_Parking__c == false && conList.Olympia_Parking__c == true){
                            accounts.Olympia_Parking__c = true;
                            isUpdated = true;        
                            newparkVal.add('Olympia Parking');
                            existingParkVal.put(conList.AccountId,newparkVal);      
                        }
                        if(conList.Account.BEX_Parking__c == false && conList.BEX_Parking__c == true){
                            accounts.BEX_Parking__c = true;
                            isUpdated = true;     
                            newparkVal.add('BEX Parking');
                            existingParkVal.put(conList.AccountId,newparkVal);         
                        }
                        if(conList.Account.Interstate_Parking__c == false && conList.Interstate_Parking__c == true){
                            accounts.Interstate_Parking__c = true;
                            isUpdated = true;   
                            newparkVal.add('Interstate Parking');
                            existingParkVal.put(conList.AccountId,newparkVal);           
                        }
                        if(conList.Account.Legacy_Parking__c == false && conList.Legacy_Parking__c == true){
                            accounts.Legacy_Parking__c = true;
                            isUpdated = true;      
                            newparkVal.add('Legacy Parking');
                            existingParkVal.put(conList.AccountId,newparkVal);        
                        }
                    }
                    
                    if(isUpdated == true){
                        accounts.Id = conList.AccountId;
                        accToUpdate.add(accounts);
                    }
                }
                if(accToUpdate.size()>0){
                    Database.upsertResult[] accUpdate = Database.upsert(accToUpdate, false);
                    for(Database.upsertResult sr : accUpdate){
                        if (sr.isSuccess()) {
                            system.debug('accUpdate==>'+sr);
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
        system.debug('MobileTrsnsBatch done');       
    }
}
/* RUN
    UpdateContactTenantAfterMobileTrsnsBatch be = new UpdateContactTenantAfterMobileTrsnsBatch();
    database.executeBatch(be);
*/
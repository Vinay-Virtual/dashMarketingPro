/***
 * Update Power Parking & Select Garages Checkbox on Account & Contact
 *  if related Maxio records exist for same Tenant
 */
global class UpdateContactTenantAfterMaxioABBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        // Date todayDate = Date.newInstance(2023, 12, 1);
        Date todayDate = System.today();
        system.debug(todayDate);
        String query = 'SELECT Id, CHRGFYNG__Contact__c, CHRGFYNG__Contact__r.Power_Parking__c, CHRGFYNG__Contact__r.Select_Garages__c, Tenant_Name__c, CreatedDate FROM CHRGFYNG__Chargify_subscription__c WHERE (CHRGFYNG__Contact__r.Power_Parking__c = false OR CHRGFYNG__Contact__r.Select_Garages__c = false) AND CHRGFYNG__Contact__c != null AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<CHRGFYNG__Chargify_subscription__c> subsList){
        if(subsList.size()>0){
            Map<Id, List<String>> contactDetails = new Map<Id, List<String>>();
            for(CHRGFYNG__Chargify_subscription__c ps:subsList){
                List<String> tenantData = new List<String>();
                if(contactDetails.containsKey(ps.CHRGFYNG__Contact__c)){
                    tenantData = contactDetails.get(ps.CHRGFYNG__Contact__c);
                    if(!tenantData.contains(ps.Tenant_Name__c)){
                        tenantData.add(ps.Tenant_Name__c);
                        contactDetails.put(ps.CHRGFYNG__Contact__c, tenantData); 
                    }
                } else {
                    tenantData.add(ps.Tenant_Name__c);
                    contactDetails.put(ps.CHRGFYNG__Contact__c, tenantData);    
                }  
            }
            Set<Id> contactIds = contactDetails.keySet();
            system.debug(contactIds);
            List<Contact> contactList = [SELECT Id, Power_Parking__c, Select_Garages__c FROM Contact WHERE Id IN: contactIds];
            for(Contact conList: contactList){
                if(contactDetails.containsKey(conList.Id)){
                    List<String> tenantData = contactDetails.get(conList.Id);
                    if(!conList.Power_Parking__c && tenantData.contains('Power Parking')){
                        conList.Power_Parking__c = true;
                    }
                    if(!conList.Select_Garages__c && tenantData.contains('Select Garages')){
                        conList.Select_Garages__c = true;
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
            //Update Account's Power Parking Checkbox
            if(updatedContactIds.size()>0){
                List<Contact> getContactList = [SELECT Id, AccountId, Power_Parking__c, Select_Garages__c, Account.Power_Parking__c, Account.Select_Garages__c FROM Contact WHERE Id IN: updatedContactIds AND AccountId IN (SELECT Id FROM Account WHERE Power_Parking__c = false OR Select_Garages__c = false)];
                if(getContactList.size()>0){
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
                            if(conList.Account.Select_Garages__c == false && conList.Select_Garages__c == true && !parkVal.contains('Select Garages')){
                                accounts.Select_Garages__c = true;
                                isUpdated = true;          
                                parkVal.add('Select Garages');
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
                            if(conList.Account.Select_Garages__c == false && conList.Select_Garages__c == true){
                                accounts.Select_Garages__c = true;
                                isUpdated = true;        
                                newparkVal.add('Select Garages');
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
    }
    global void finish(Database.BatchableContext BC){
        system.debug('Maxio Subs done');       
    }
}
/* RUN
    UpdateContactTenantAfterMaxioABBatch be = new UpdateContactTenantAfterMaxioABBatch();
    database.executeBatch(be);
*/
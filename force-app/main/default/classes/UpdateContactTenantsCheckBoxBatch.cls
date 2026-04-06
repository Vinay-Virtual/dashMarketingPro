global class UpdateContactTenantsCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;

	// global UpdateContactTenantsCheckBoxBatch() {
	// 	defaultContactId = '';
	// }
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Date todayDate = Date.newInstance(2023, 12, 28);
        Date todayDate = System.today();
        system.debug(todayDate);
        String query = 'SELECT Id, Name, Olympia_Parking__c,Power_Parking__c,BEX_Parking__c, (SELECT Id FROM Parkit_Monthly_Subscriptions__r WHERE Tenant_Name__c = \'Olympia Parking\' LIMIT 1 ), (SELECT Id FROM CHRGFYNG__Chargify_subscriptions__r LIMIT 1 ), (SELECT Id, Tenant_Name__c  FROM Mobile_Transactions1__r) FROM Contact WHERE (Power_Parking__c = false OR Olympia_Parking__c = false OR BEX_Parking__c = false) AND DAY_ONLY(CreatedDate) =: todayDate';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        if(conList.size()>0){
            List<Contact> updateContactList = new List<Contact>();
            for(Contact con :conList){
                // system.debug(con);
                Contact updateContact = new Contact();
                Boolean isUpdate = false;
                List<Parkit_Monthly_Subscription__c> parkitSubs = con.Parkit_Monthly_Subscriptions__r;
                List<CHRGFYNG__Chargify_subscription__c> chargSubs = con.CHRGFYNG__Chargify_subscriptions__r;
                if(parkitSubs.size()>0 && con.Olympia_Parking__c == false){
                    updateContact.Olympia_Parking__c = true;
                    isUpdate = true;
                }
                if(chargSubs.size()>0 && con.Power_Parking__c == false){
                    updateContact.Power_Parking__c = true;
                    isUpdate = true;
                }
                List<Mobile_Transaction2__c> mobTransaction = con.Mobile_Transactions1__r;
                if(mobTransaction.size()>0){
                    Boolean olympiaPark = false;
                    Boolean powerPark = false;
                    Boolean bexPark = false;
                    for(Mobile_Transaction2__c mobTrans: mobTransaction){
                        if(mobTrans.Tenant_Name__c == 'Olympia Parking' && !olympiaPark && con.Olympia_Parking__c == false){
                            updateContact.Olympia_Parking__c = true;
                            isUpdate = true;
                            olympiaPark = true;
                        }
                        if(mobTrans.Tenant_Name__c == 'Power Parking' && !powerPark && con.Power_Parking__c == false){
                            updateContact.Power_Parking__c = true;
                            isUpdate = true;
                            powerPark = true;
                        }
                        if(mobTrans.Tenant_Name__c == 'BEX Parking' && !bexPark && con.BEX_Parking__c == false){
                            updateContact.BEX_Parking__c = true;
                            isUpdate = true;
                            bexPark = true;
                        }
                    }
                    //system.debug(con.Id+'==='+ olympiaPark +'==='+ powerPark);
                }
                if(isUpdate){
                    updateContact.Id = con.Id;
                    system.debug(updateContact);
                    updateContactList.add(updateContact);
                }            
            }
            if(updateContactList.size()>0){
                Database.upsertResult[] srList = Database.upsert(updateContactList, false);
                for(Database.upsertResult sr : srList){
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
    global void finish(Database.BatchableContext BC){
        system.debug('done');       
    }
}
/* RUN
    UpdateContactTenantsCheckBoxBatch be = new UpdateContactTenantsCheckBoxBatch();
    database.executeBatch(be);
*/
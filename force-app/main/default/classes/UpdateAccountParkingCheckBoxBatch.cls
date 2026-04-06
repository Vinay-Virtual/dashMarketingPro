global class UpdateAccountParkingCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Olympia_Parking__c, (SELECT Id, AccountId, Olympia_Parking__c FROM Contacts) FROm Account WHERE Olympia_Parking__c = false AND Id In (SELECT AccountId FROm Contact WHERE  Olympia_Parking__c = true)';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> accList){
        List<Account> accToUpdate = new List<Account>();
        for(Account acc:accList){
            Account accounts = new Account();
            Boolean isUpdated = false;
            if(acc.Contacts.size()>0){
                for(Contact con:acc.Contacts){
                    Boolean isOlympia = false;
                    if(con.AccountId == acc.Id){
                        if(acc.Olympia_Parking__c == false && isOlympia == false && con.Olympia_Parking__c == true){
                            accounts.Olympia_Parking__c = true;
                            isOlympia = true;
                            isUpdated = true;              
                        }
                    }
                }
                if(isUpdated == true){
                    accounts.Id = acc.Id;
                    accToUpdate.add(accounts);
                }
            }
        }
        if(accToUpdate.size()>0){
            Database.upsertResult[] srList = Database.upsert(accToUpdate, false);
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
    global void finish(Database.BatchableContext BC){
        system.debug('Account Checkbox done');       
    }
}
/* RUN
    UpdateAccountParkingCheckBoxBatch be = new UpdateAccountParkingCheckBoxBatch();
    database.executeBatch(be);
*/
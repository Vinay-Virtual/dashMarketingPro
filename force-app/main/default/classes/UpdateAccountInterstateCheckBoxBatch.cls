global class UpdateAccountInterstateCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Interstate_Parking__c, (SELECT Id, AccountId, Interstate_Parking__c FROM Contacts) FROm Account WHERE Interstate_Parking__c = false AND Id In (SELECT AccountId FROm Contact WHERE  Interstate_Parking__c = true)';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> accList){
        List<Account> accToUpdate = new List<Account>();
        for(Account acc:accList){
            Account accounts = new Account();
            Boolean isUpdated = false;
            if(acc.Contacts.size()>0){
                for(Contact con:acc.Contacts){
                    Boolean isInter = false;
                    if(con.AccountId == acc.Id){
                        if(acc.Interstate_Parking__c == false && isInter == false && con.Interstate_Parking__c == true){
                            accounts.Interstate_Parking__c = true;
                            isInter = true;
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
    UpdateAccountInterstateCheckBoxBatch be = new UpdateAccountInterstateCheckBoxBatch();
    database.executeBatch(be);
*/
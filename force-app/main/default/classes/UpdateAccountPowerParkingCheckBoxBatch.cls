global class UpdateAccountPowerParkingCheckBoxBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Power_Parking__c, (SELECT Id, AccountId, Power_Parking__c FROM Contacts) FROm Account WHERE Power_Parking__c = false AND Id In (SELECT AccountId FROm Contact WHERE  Power_Parking__c = true)';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> accList){
        List<Account> accToUpdate = new List<Account>();
        for(Account acc:accList){
            Account accounts = new Account();
            Boolean isUpdated = false;
            if(acc.Contacts.size()>0){
                for(Contact con:acc.Contacts){
                    Boolean isPower = false;
                    if(con.AccountId == acc.Id){
                        if(acc.Power_Parking__c == false && isPower == false && con.Power_Parking__c == true){
                            accounts.Power_Parking__c = true;
                            isPower = true;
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
    UpdateAccountPowerParkingCheckBoxBatch be = new UpdateAccountPowerParkingCheckBoxBatch();
    database.executeBatch(be);
*/
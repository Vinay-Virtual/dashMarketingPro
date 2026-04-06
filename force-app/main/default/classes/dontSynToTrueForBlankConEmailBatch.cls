/** Update Dont_Sync_to_MC__c =true for null email */
global class dontSynToTrueForBlankConEmailBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Email, Dont_Sync_to_MC__c FROM Contact WHERE Email = null and Dont_Sync_to_MC__c = false';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        if(conList.size()>0){
            for(Contact con: conList){
                con.Dont_Sync_to_MC__c = true;
            }
            Database.SaveResult[] srList = Database.update(conList, false);
            for(Database.SaveResult sr : srList){
                if (sr.isSuccess()) {
                    system.debug('###conList sr==>'+sr);
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Update Contact fields: ' + err.getFields());
                    }
                }     
            } 
        }
    }

    global void finish(Database.BatchableContext BC){
        system.debug('###Blank Contact Updated');    
        dontSynToTrueForSelectGaragesBatch be = new dontSynToTrueForSelectGaragesBatch();
        database.executeBatch(be);
    }
}
/* RUN
    dontSynToTrueForBlankConEmailBatch be = new dontSynToTrueForBlankConEmailBatch();
    database.executeBatch(be);
*/
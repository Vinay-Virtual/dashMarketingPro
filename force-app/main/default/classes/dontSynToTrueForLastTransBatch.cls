/** Update Dont_Sync_to_MC__c =true for Contacts havoing 6 months old Trans   */
global class dontSynToTrueForLastTransBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
         String query = 'SELECT Id, Email, Dont_Sync_to_MC__c, Last_Trans_Created__c FROM Contact Where Dont_Sync_to_MC__c = false ';
         return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        Date before6Months = System.today().addMonths(-6);
        for(Contact con:conList){
            if(con.Last_Trans_Created__c < before6Months){
       			con.Dont_Sync_to_MC__c = true;         
            }
        }
        //system.debug(conList);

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

    global void finish(Database.BatchableContext BC){
        system.debug('Contact Updated');    
    }
}
/* RUN
    dontSynToTrueForLastTransBatch be = new dontSynToTrueForLastTransBatch();
    database.executeBatch(be);
*/
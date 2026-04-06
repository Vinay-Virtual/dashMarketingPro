/** Update Dont_Sync_to_MC__c =true for ovg = true & trans Venue NOT EQUAL to Park Lower Hill   */
global class dontSynToTrueForOVGBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        String venue = 'Park Lower Hill';
        String query = 'Select Id, Dont_Sync_to_MC__c, (Select Id From Mobile_Transactions1__r Where Venue__r.Name =: venue Limit 1) From Contact WHere Power_Parking__c = false And Olympia_Parking__c = false And BEX_Parking__c = false And OVG__c = true And Select_Garages__c = false And Park1_Chicago__c = false And ParkX__c = false And Denison__c = false And Riverside__c = false And Millennium_Garages__c = false And Dont_Sync_to_MC__c = false';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Contact> conList){
        if(conList.size()>0){
            for(Contact con:conList){
                if(con.Mobile_Transactions1__r.size() == 0){
                    con.Dont_Sync_to_MC__c = true;   
                }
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
        system.debug('###OVG Contact Updated');   
        //dontSynToTrueForLastTransBatch be = new dontSynToTrueForLastTransBatch();
        //database.executeBatch(be); 
    }
}
/* RUN
    dontSynToTrueForOVGBatch be = new dontSynToTrueForOVGBatch();
    database.executeBatch(be);
*/
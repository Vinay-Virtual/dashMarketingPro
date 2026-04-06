/** Update Dont_Sync_to_MC__c =true for Select Garages = true only */
global class dontSynToTrueForSelectGaragesBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'Select Id, Name, Tenant_Name__c, Email,Legacy_parking__c,Power_Parking__c,Olympia_Parking__c,BEX_Parking__c,OVG__c,Interstate_Parking__c,Select_Garages__c,Park1_Chicago__c,ParkX__c,Denison__c,Riverside__c,Millennium_Garages__c, Dont_Sync_to_MC__c FRom Contact WHere Legacy_parking__c = false AND Power_Parking__c = false And Olympia_Parking__c = false And BEX_Parking__c = false And OVG__c = false And Interstate_Parking__c = false And Select_Garages__c = true And Park1_Chicago__c = false And ParkX__c = false And Denison__c = false And Riverside__c = false And Millennium_Garages__c = false AND Dont_Sync_to_MC__c = false';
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
        system.debug('###Select Garages Contact Updated'); 
        dontSynToTrueForInterstateBatch be = new dontSynToTrueForInterstateBatch();
        database.executeBatch(be);   
    }
}
/* RUN
    dontSynToTrueForSelectGaragesBatch be = new dontSynToTrueForSelectGaragesBatch();
    database.executeBatch(be);
*/
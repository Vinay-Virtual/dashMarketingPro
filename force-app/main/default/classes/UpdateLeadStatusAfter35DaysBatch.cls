global class UpdateLeadStatusAfter35DaysBatch implements Database.Batchable<sObject>, Database.Stateful{
    global String defaultContactId;
    global Database.QueryLocator start(Database.BatchableContext BC){
        Date before35Days = System.today()-35;
        String status = 'Dormant';
        String query = 'SELECT Id, Name,CreatedDate FROM Lead WHERE IsConverted = false AND Status !=: status AND CreatedDate <: before35Days ORDER By CreatedDate ASC';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Lead> leadList){
        List<Lead> leadToUpdate = new List<Lead>();
        if(leadList.size()>0){
            for(Lead ld: leadList){
                ld.Status = 'Dormant';
                ld.Lead_Status_Update_Date__c = System.today();
                leadToUpdate.add(ld);
            }
            if(leadToUpdate.size()>0){
                UPDATE leadToUpdate;
            }
        } 
    }
    global void finish(Database.BatchableContext BC){
        system.debug('Lead Status Udpated');    
    }
}
/* RUN
    UpdateLeadStatusAfter35DaysBatch be = new UpdateLeadStatusAfter35DaysBatch();
    database.executeBatch(be);
*/
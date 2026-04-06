global class CreateMonthlySubscriptionInvoiceBatch implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Name__c, Parking_Monthly_Subscription__r.Name, Start_Date__c, End_Date__c, Total_Rate__c,Parking_Monthly_Subscription__c FROM Monthly_Subscription_Component__c WHERE Status__c = \'Active\' AND RecordType.Name = \'BEX Parking\' ';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Monthly_Subscription_Component__c> subsComp){
        Date todayDate = system.today();
        //system.debug('todayDate==>'+todayDate);
        Date firstDayNextMonth = todayDate.addMonths(1).toStartOfMonth();
        Integer currentYear = todayDate.year();
        Integer currentMonth = todayDate.month();
        //Date fifteenthNextMonth = firstDayNextMonth.addDays(14); // Adding 14 days to the first day of next month
        //System.debug('15th of Next Month: ' + fifteenthNextMonth);
        List<Monthly_Subscription_Invoice__c> subInvoiceToInsert = new List<Monthly_Subscription_Invoice__c>();
        for(Monthly_Subscription_Component__c subs : subsComp){
            Integer subsDays = 0;
            Boolean isEndDateBlank = false;
            system.debug(subs.Id+'=='+subs.Start_Date__c +'=='+ subs.End_Date__c);
            if(subs.End_Date__c != null){
                subsDays = todayDate.daysBetween(subs.End_Date__c);
            } else {
                isEndDateBlank = true;
            }
             system.debug('subsDays==>'+subsDays);
            if(subsDays > 30 || isEndDateBlank){
                String invoiceName = currentMonth+'-'+currentYear+'-'+subs.Name__c+'-'+subs.Parking_Monthly_Subscription__r.Name;
                Monthly_Subscription_Invoice__c subInvoice = new Monthly_Subscription_Invoice__c();
                subInvoice.Name = invoiceName;
                subInvoice.Issue_Date__c = todayDate;
                subInvoice.Due_Date__c = firstDayNextMonth;
                subInvoice.Invoice_Amount__c = subs.Total_Rate__c;
                subInvoice.Parking_Monthly_Subscription__c = subs.Parking_Monthly_Subscription__c;
                subInvoice.Monthly_Subscription_Component__c = subs.Id;
                subInvoiceToInsert.add(subInvoice);
            }   
        }
        if(subInvoiceToInsert.size()>0){
            system.debug('subInvoiceToInsert==>'+subInvoiceToInsert);
            INSERT subInvoiceToInsert;
        }
    }
    global void finish(Database.BatchableContext BC){
        system.debug('Invoice Inserted successfully!');     
    }
}
/* RUN
    CreateMonthlySubscriptionInvoiceBatch be = new CreateMonthlySubscriptionInvoiceBatch();
    database.executeBatch(be);
*/
public class SubscriptionListOlympiaParkingController {
    @AuraEnabled
    public static Integer countTotalContactList(String locVal, String statusVal, String searchVal, String startdateVal, String enddateVal){
        String soqlQuery = 'SELECT count(Id) totals FROM Parkit_Monthly_Subscription__c WHERE';
        if(statusVal != 'all'){
            soqlQuery += ' Status__c =: statusVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Contact__r.Email LIKE :searchVal OR Contact__r.Phone LIKE :searchVal) AND';
        }
        if(startdateVal != 'all'){
            if(startdateVal == 'TODAY'){
                soqlQuery += ' Start_Date__c = TODAY AND';
            }
            if(startdateVal == 'YESTERDAY'){
                soqlQuery += ' Start_Date__c = YESTERDAY AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(startdateVal == 'This_Month'){
                soqlQuery += ' Start_Date__c = THIS_MONTH AND';
            }
            else if(startdateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                system.debug(year+'=='+month);
                soqlQuery += ' CALENDAR_MONTH(Start_Date__c) =: month AND CALENDAR_YEAR(Start_Date__c) =:year AND';
            }
        }
        if(enddateVal != 'all'){
            if(enddateVal == 'TODAY'){
                soqlQuery += ' End_Date__c = TODAY AND';
            }
            if(enddateVal == 'YESTERDAY'){
                soqlQuery += ' End_Date__c = YESTERDAY AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(enddateVal == 'This_Month'){
                soqlQuery += ' End_Date__c = THIS_MONTH AND';
            }
            else if(enddateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                system.debug(year+'=='+month);
                soqlQuery += ' CALENDAR_MONTH(End_Date__c) =: month AND CALENDAR_YEAR(End_Date__c) =:year AND';
            }
        }
        soqlQuery += ' Contact__c != null AND Tenant_Name__c = \'Olympia Parking\'';
        system.debug('soqlQuery=>'+soqlQuery);
        List<AggregateResult> contList = Database.query(soqlQuery);
        system.debug('contList=>'+contList);
        Integer totalSubs = 0;
        for(AggregateResult tot:contList){
            totalSubs = (Integer)tot.get('totals');
        }
        system.debug('totalSubs=>'+totalSubs);
        return totalSubs;
    }

    @AuraEnabled
    public static List<Site_Information__c> parkingLocationList(){
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Olympia Parking' AND Stage__c = 'Active Contract' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    public static List<String> getPicklistValues(String parentObject, String fieldName){
        List<String> values = new List<String>();
        List<Schema.DescribeSobjectResult> results = Schema.describeSObjects(new List<String>{parentObject});
        for(Schema.DescribeSobjectResult res : results) {
            for (Schema.PicklistEntry entry : res.fields.getMap().get(fieldName).getDescribe().getPicklistValues()) 
            {
                if (entry.isActive()) {
                    values.add(entry.getLabel());
                }
            }
        }
        return values;
    }

    @AuraEnabled
    public static List <listViewWrapper> getSubscriptionList(Integer offsetRecords, String locVal, String statusVal, String searchVal, String startdateVal, String enddateVal) {
        system.debug('statusVal==>'+statusVal);
        String soqlQuery = 'SELECT Id,Contact__r.Name,Contact__r.Email, Contact__r.Phone, Contact__r.ParkIt_Id__c, Name, Parking_Location__r.Name,Status__c, Start_Date__c, End_Date__c, Tenant_Name__c FROM Parkit_Monthly_Subscription__c WHERE ';
        if(statusVal != 'all'){
            soqlQuery += ' Status__c =: statusVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Contact__r.Email LIKE :searchVal OR Contact__r.Phone LIKE :searchVal) AND';
        }
        if(startdateVal != 'all'){
            if(startdateVal == 'TODAY'){
                soqlQuery += ' Start_Date__c = TODAY AND';
            }
            if(startdateVal == 'YESTERDAY'){
                soqlQuery += ' Start_Date__c = YESTERDAY AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(startdateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' Start_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(startdateVal == 'This_Month'){
                soqlQuery += ' Start_Date__c = THIS_MONTH AND';
            }
            else if(startdateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                system.debug(year+'=='+month);
                soqlQuery += ' CALENDAR_MONTH(Start_Date__c) =: month AND CALENDAR_YEAR(Start_Date__c) =:year AND';
            }
        }
        if(enddateVal != 'all'){
            if(enddateVal == 'TODAY'){
                soqlQuery += ' End_Date__c = TODAY AND';
            }
            if(enddateVal == 'YESTERDAY'){
                soqlQuery += ' End_Date__c = YESTERDAY AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(enddateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' End_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(enddateVal == 'This_Month'){
                soqlQuery += ' End_Date__c = THIS_MONTH AND';
            }
            else if(enddateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                system.debug(year+'=='+month);
                soqlQuery += ' CALENDAR_MONTH(End_Date__c) =: month AND CALENDAR_YEAR(End_Date__c) =:year AND';
            }
        }
        soqlQuery += ' Contact__c != null AND Tenant_Name__c = \'Olympia Parking\' ORDER BY Start_Date__c desc LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Parkit_Monthly_Subscription__c> subsList = Database.query(soqlQuery);
        system.debug('subsList==>'+subsList);

        List<listViewWrapper> oListViewWrapper = new List<listViewWrapper>();
        for(Parkit_Monthly_Subscription__c ccs:subsList){
            listViewWrapper oWrapper = new listViewWrapper();
            oWrapper.contactId = ccs.Contact__c;
            oWrapper.contactName = ccs.Contact__r.Name;
            oWrapper.contactEmail = ccs.Contact__r.Email;
            oWrapper.contactPhone = ccs.Contact__r.Phone;
            oWrapper.parkIt = ccs.Contact__r.ParkIt_Id__c;
            oWrapper.parkingLocation = ccs.Parking_Location__r.Name;
            oWrapper.status = ccs.Status__c;
            if(ccs.Start_Date__c != null){
                Datetime start_date = ccs.Start_Date__c;
                String startDate = start_date.format('MMMM d, yyyy');
                oWrapper.startDate = startDate;
            }
            if(ccs.End_Date__c != null){
                Datetime end_date = ccs.End_Date__c;
                String endDate = end_date.format('MMMM d, yyyy');
                oWrapper.endDate = endDate;
            }
            oListViewWrapper.add(oWrapper);
        }
        return oListViewWrapper;

    }
    /*wrapper class to store listView details*/ 
    public class listViewWrapper{
        @AuraEnabled public string contactId{get;set;}
        @AuraEnabled public string contactName{get;set;}
        @AuraEnabled public string contactEmail{get;set;}
        @AuraEnabled public string contactPhone{get;set;}
        @AuraEnabled public string parkIt{get;set;} 
        @AuraEnabled public string parkingLocation{get;set;} 
        @AuraEnabled public string status{get;set;}
        @AuraEnabled public string startDate{get;set;} 
        @AuraEnabled public string endDate{get;set;} 
    }
}
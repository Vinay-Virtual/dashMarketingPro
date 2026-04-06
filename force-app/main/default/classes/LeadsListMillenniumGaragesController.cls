public with sharing class LeadsListMillenniumGaragesController {
    @AuraEnabled
    public static Integer countTotalLeadList(String statusVal, String locVal, String sourceVal, String dateVal,String productVal,String searchVal){
        system.debug(statusVal+','+ locVal+','+sourceVal+','+dateVal);
        String soqlQuery = 'SELECT count(Id) totals FROM Lead WHERE';
        if(statusVal != 'all'){
            soqlQuery += ' Status =: statusVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(sourceVal != 'all'){
            soqlQuery += ' LeadSource =: sourceVal AND';
        }
        if(dateVal != 'all'){
            if(dateVal == 'TODAY'){
                soqlQuery += ' CreatedDate = TODAY AND';
            }
            if(dateVal == 'YESTERDAY'){
                soqlQuery += ' CreatedDate = YESTERDAY AND';
            }
            else if(dateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:7 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:60 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:90 AND';
            }
            else if(dateVal == 'This_Month'){
                soqlQuery += ' CreatedDate = THIS_MONTH AND';
            }
            else if(dateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                system.debug(year+'=='+month);
                soqlQuery += ' CALENDAR_MONTH(CreatedDate) =: month AND CALENDAR_YEAR(CreatedDate) =:year AND';
            }
        }
        if(productVal != 'all'){
            soqlQuery += ' Form_Product__c=: productVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Email LIKE :searchVal OR Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Millennium Garages\' ';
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
    public static List<String> getLeadPicklistValues(String parentObject, String fieldName){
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
    public static String getObjectRecordTypes(String objectApiName, String devName) {
        List<RecordType> recType =  [SELECT Id FROM RecordType WHERE SObjectType = :objectApiName AND DeveloperName =: devName];
        String recId = '';
        if(recType.size()>0){
            recId = recType[0].Id;
        }
        return recId;
    }
    
    @AuraEnabled
    public static List<Site_Information__c> parkingLocationList(){
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Millennium Garages' AND Stage__c = 'Active Contract' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    /** Get Leads List */
    public static List <Lead> getLeadList(Integer offsetRecords, String statusVal, String locVal, String sourceVal, String dateVal,String productVal,String searchVal) {
        system.debug(statusVal +'=='+ locVal +'=='+ sourceVal +'--'+dateVal);
        String soqlQuery = 'SELECT Id, Email, Phone, Name, Company, Parking_Location__c, Parking_Location__r.Name, LeadSource, Status, CreatedDate,of_Spaces__c, Estimated_Start_Timeframe__c, Form_Product__c, Page_Title__c, Monthly_Converted_Date__c, ConvertedDate FROM Lead WHERE';
        if(statusVal != 'all'){
            soqlQuery += ' Status =: statusVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(sourceVal != 'all'){
            soqlQuery += ' LeadSource =: sourceVal AND';
        }
        /*if(dateVal != null && dateVal != ''){
            Date myDate = Date.valueOf(dateVal);
            soqlQuery += ' DAY_ONLY(CreatedDate) =: myDate AND';
        }*/
        if(dateVal != 'all'){
            if(dateVal == 'TODAY'){
                soqlQuery += ' CreatedDate = TODAY AND';
            }
            if(dateVal == 'YESTERDAY'){
                soqlQuery += ' CreatedDate = YESTERDAY AND';
            }
            else if(dateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:7 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:60 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' CreatedDate >= LAST_N_DAYS:90 AND';
            }
            else if(dateVal == 'This_Month'){
                soqlQuery += ' CreatedDate = THIS_MONTH AND';
            }
            else if(dateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().addMonths(-1).month();
                soqlQuery += ' CALENDAR_MONTH(CreatedDate) =: month AND CALENDAR_YEAR(CreatedDate) = :year AND';
            }
        }
        if(productVal != 'all'){
            soqlQuery += ' Form_Product__c=: productVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Email LIKE :searchVal OR Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Millennium Garages\' ORDER BY CreatedDate DESC LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Lead> leadList = Database.query(soqlQuery);
        // system.debug('leadList=>'+leadList);
        return leadList;
    }
    @AuraEnabled
    public static List<Picklist_Filter__c> getFilterData(String objName, String recordType){
        return GetPicklistValuesController.getPickLists(objName, recordType);
    }
}
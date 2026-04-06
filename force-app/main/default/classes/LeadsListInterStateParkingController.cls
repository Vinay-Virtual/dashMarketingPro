public class LeadsListInterStateParkingController {
    @AuraEnabled
    public static Integer countTotalLeadList(String statusVal, String sourceVal, String stateVal, String regionVal, String locVal, String dateVal, String searchVal){
        system.debug(statusVal+','+ locVal+','+sourceVal+','+dateVal+','+regionVal);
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
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Email LIKE :searchVal OR Phone LIKE :searchVal) AND';
        }
        if(stateVal != 'all'){
            soqlQuery += ' Parking_Location__r.State__c =: stateVal AND';
        }
        if(regionVal != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: regionVal AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Interstate Parking\' ';
        List<AggregateResult> contList = Database.query(soqlQuery);
        Integer totalSubs = 0;
        for(AggregateResult tot:contList){
            totalSubs = (Integer)tot.get('totals');
        }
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
    public static List<Site_Information__c> stateList(){
        Set<String> stateExist = new Set<String>(); 
        List<Site_Information__c> uniqueStateList = new List<Site_Information__c>();
        List<Site_Information__c> locationslist = [SELECT Id, Name, State__c FROM Site_Information__c WHERE Tenant_Name__c = 'Interstate Parking' AND State__c != '' ORDER BY Name ASC];
        for(Site_Information__c loc: locationslist){
            if(!stateExist.contains(loc.State__c)){
                stateExist.add(loc.State__c);
                uniqueStateList.add(loc);
            }
        }
        return uniqueStateList;
    }

    @AuraEnabled
    public static List<Site_Information__c> cityList(String selectedState){
        Set<String> cityExist = new Set<String>();
        List<Site_Information__c> uniqueCityList = new List<Site_Information__c>();
        String soqlQuery = 'SELECT Id, Name, Region_Val__c, State__c FROM Site_Information__c WHERE Tenant_Name__c = \'Interstate Parking\' AND Region_Val__c != null ';
        if(selectedState != 'all'){
            soqlQuery += ' AND State__c =: selectedState ';
        }
        soqlQuery += ' ORDER BY Name ASC ';
        List<Site_Information__c> locationslist = Database.query(soqlQuery);
        //system.debug('locationslist==>'+locationslist);
        for(Site_Information__c loc: locationslist){
            if(!cityExist.contains(loc.Region_Val__c)){
                cityExist.add(loc.Region_Val__c);
                uniqueCityList.add(loc);
            }
        }
        return uniqueCityList;
    }

    @AuraEnabled
    public static List<Site_Information__c> parkingLocationList(String selectedState, String selectedCity){
        String soqlQuery = 'SELECT Id, Name, Region_Val__c, State__c FROM Site_Information__c WHERE Tenant_Name__c = \'Interstate Parking\' ';
        if(selectedState != 'all'){
            soqlQuery += ' AND State__c =: selectedState ';
        }
        if(selectedCity != 'all'){
            soqlQuery += ' AND Region_Val__c =: selectedCity ';
        }
        soqlQuery += ' ORDER BY Name ASC ';
        List<Site_Information__c> locationslist = Database.query(soqlQuery);
        return locationslist;
    }

    @AuraEnabled
    /** Get Leads List */
    public static List <Lead> getLeadList(Integer offsetRecords, String statusVal, String sourceVal, String stateVal, String regionVal, String locVal, String dateVal, String searchVal) {
        system.debug(statusVal +'=='+ sourceVal +'=='+ stateVal +'--'+regionVal +'--'+locVal +'--'+dateVal +'--'+searchVal);
        //system.debug('regionVal==>'+regionVal);
        String soqlQuery = 'SELECT Id, Email, Phone, Name, Company, Parking_Location__r.Name, LeadSource, Status, CreatedDate,of_Spaces__c, Estimated_Start_Timeframe__c, Parking_Location__r.State__c, Parking_Location__r.Region_Val__c, Monthly_Converted_Date__c, ConvertedDate FROM Lead WHERE';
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
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Email LIKE :searchVal OR Phone LIKE :searchVal) AND';
        }
        if(stateVal != 'all'){
            soqlQuery += ' Parking_Location__r.State__c =: stateVal AND';
        }
        if(regionVal != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: regionVal AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Interstate Parking\' ORDER BY CreatedDate DESC LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Lead> leadList = Database.query(soqlQuery);
        system.debug('leadList=>'+leadList);
        return leadList;
    }
     @AuraEnabled
    public static List<Picklist_Filter__c> getFilterData(String objName, String recordType){
        return GetPicklistValuesController.getPickLists(objName, recordType);
    }
}
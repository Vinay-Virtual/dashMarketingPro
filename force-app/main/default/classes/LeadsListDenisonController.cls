public with sharing class LeadsListDenisonController {
    @AuraEnabled
    public static Integer countTotalLeadList(List<String> northgateLocs, String statusVal, String sourceVal, String stateVal, String regionVal, String locVal, String dateVal,String productVal, String searchVal){
        String profileName = getProfile();
        //system.debug('northgateLocs==>'+northgateLocs);
        system.debug(statusVal+','+ locVal+','+sourceVal+','+dateVal+','+ stateVal +','+regionVal +','+productVal);
        system.debug('searchVal==>'+searchVal);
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
        if(productVal != 'all'){
            soqlQuery += ' Form_Product__c=: productVal AND';
        }
        if(profileName == 'Simon Group'){
            soqlQuery += ' Parking_Location__r.Name IN: northgateLocs AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Denison\' ';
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
    public static List<Site_Information__c> stateList(List<String> northgateLocs){
        String profileName = getProfile();
        Set<String> stateExist = new Set<String>(); 
        List<Site_Information__c> uniqueStateList = new List<Site_Information__c>();
        String soqlQuery = 'SELECT Id, Name, State__c FROM Site_Information__c WHERE Tenant_Name__c = \'Denison\' AND State__c != null';
        if(profileName == 'Simon Group'){
             soqlQuery += ' AND Name IN: northgateLocs';
        }
        soqlQuery += ' ORDER BY Name ASC ';
        List<Site_Information__c> locationslist = Database.query(soqlQuery);
        for(Site_Information__c loc: locationslist){
            if(!stateExist.contains(loc.State__c)){
                stateExist.add(loc.State__c);
                uniqueStateList.add(loc);
            }
        }
        return uniqueStateList;
    }

    @AuraEnabled
    public static List<Site_Information__c> cityList(String selectedState,List<String> northgateLocs){
        String profileName = getProfile();
        Set<String> cityExist = new Set<String>();
        List<Site_Information__c> uniqueCityList = new List<Site_Information__c>();
        String soqlQuery = 'SELECT Id, Name, Region_Val__c, State__c FROM Site_Information__c WHERE Tenant_Name__c = \'Denison\' AND Region_Val__c != null ';
        if(selectedState != 'all'){
            soqlQuery += ' AND State__c =: selectedState ';
        }
        if(profileName == 'Simon Group'){
             soqlQuery += ' AND Name IN: northgateLocs';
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
    public static List<Site_Information__c> parkingLocationList(String selectedState, String selectedCity,List<String> northgateLocs){
        //system.debug('northgateLocs==>'+northgateLocs);
        String profileName = getProfile();
        String soqlQuery = 'SELECT Id, Name, Region_Val__c, State__c FROM Site_Information__c WHERE Tenant_Name__c = \'Denison\' ';
        if(profileName == 'Simon Group'){
            soqlQuery += ' AND Name IN: northgateLocs';
        }
        if(selectedState != 'all'){
            soqlQuery += ' AND State__c =: selectedState ';
        }
        if(selectedCity != 'all'){
            soqlQuery += ' AND Region_Val__c =: selectedCity ';
        }
        
        soqlQuery += ' ORDER BY Name ASC ';
        system.debug('soqlQuery==>'+soqlQuery);
        List<Site_Information__c> locationslist = Database.query(soqlQuery);
        return locationslist;
    }

    @AuraEnabled
    /** Get Leads List */
    public static List <Lead> getLeadList(Integer offsetRecords,List<String> northgateLocs, String statusVal, String sourceVal, String stateVal, String regionVal, String locVal, String dateVal,String productVal, String searchVal) {
        system.debug(statusVal +'=='+ sourceVal +'=='+ stateVal +'--'+regionVal +'--'+locVal +'--'+dateVal +'--'+searchVal);
        String profileName = getProfile();
        String soqlQuery = 'SELECT Id, Email, Phone, Name, Company, Parking_Location__r.Name, LeadSource, Status, CreatedDate,of_Spaces__c, Estimated_Start_Timeframe__c, Parking_Location__r.State__c, Parking_Location__r.Region_Val__c, Monthly_Converted_Date__c, ConvertedDate, Form_Product__c FROM Lead WHERE';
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
        if(productVal != 'all'){
            soqlQuery += ' Form_Product__c=: productVal AND';
        }
        if(profileName == 'Simon Group'){
            soqlQuery += ' Parking_Location__r.Name IN: northgateLocs AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Denison\' ORDER BY CreatedDate desc LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Lead> leadList = Database.query(soqlQuery);
        // system.debug('leadList=>'+leadList);
        return leadList;
    }
    @AuraEnabled
    public static List<Picklist_Filter__c> getFilterData(String objName, String recordType){
        return GetPicklistValuesController.getPickLists(objName, recordType);
    }

    @AuraEnabled
    public static string getProfile(){
        return [
                SELECT Profile.Name
                FROM User
                WHERE Id = :UserInfo.getUserId()
            ].Profile.Name;
    }
}
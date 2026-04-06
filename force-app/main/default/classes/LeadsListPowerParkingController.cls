public class LeadsListPowerParkingController {
    // @AuraEnabled
    // public static string getSitesUrl(){
    //     system.debug('test');
    //     system.debug(URL.getOrgDomainUrl().getHost());
    //     system.debug(URL.getOrgDomainUrl().toExternalForm());
    //     system.debug(DomainCreator.getOrgMyDomainHostname());
    //     system.debug(DomainCreator.getLightningHostname());
    //     Site mySite = [select Id from Site where Name = 'Power_Parking'];
    //     SiteDetail mySiteDetail = [select SecureURL from SiteDetail where DurableId = :mySite.Id];
    //     return mySiteDetail.SecureURL;
    // }
    @AuraEnabled
    public static Integer countTotalLeadList(String statusVal, String locVal, String sourceVal, String dateVal,String searchVal){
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
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Email LIKE :searchVal OR Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Power Parking\' ';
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
    public static List<Site_Information__c> parkingLocationList(){
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Power Parking' AND Stage__c = 'Active Contract' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    /** Get Leads List */
    public static List <Lead> getLeadList(Integer offsetRecords, String statusVal, String locVal, String sourceVal, String dateVal,String searchVal) {
        system.debug(statusVal +'=='+ locVal +'=='+ sourceVal +'--'+dateVal);
        String soqlQuery = 'SELECT Id, Email, Phone, Name, Company, Parking_Location__r.Name, LeadSource, Status, CreatedDate,of_Spaces__c, Estimated_Start_Timeframe__c, Monthly_Converted_Date__c, ConvertedDate, Sales_Contacted__c FROM Lead WHERE';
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
        soqlQuery += ' Tenant_Name__c = \'Power Parking\' ORDER BY CreatedDate DESC LIMIT 100 OFFSET :offsetRecords';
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
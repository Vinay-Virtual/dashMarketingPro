public with sharing class BDOppListPowerParkingController {
    @AuraEnabled
    public static Integer countTotalOppList(String stageName, String locVal, String locRegion, String locBays, String locType,String searchVal){
        String soqlQuery = 'SELECT count(Id) totals FROM Opportunity WHERE';
        if(stageName != 'all'){
            soqlQuery += ' StageName =: stageName AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(locRegion != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: locRegion AND';
        }
        if(locBays != 'all'){
            if(locBays == 'Less than 50'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 50 AND';
            }
            else if(locBays == 'Less than 100'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 100 AND';
            }
            else if(locBays == 'Less than 200'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 200 AND';
            }
            else if(locBays == 'Less than 500'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 500 AND';
            }
            else if(locBays == 'Greater than 500'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c >= 500 AND';
            }    
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Account.Name LIKE :searchVal) AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Power Parking\' AND RecordType.DeveloperName = \'Business_Development_Power_Parking\'';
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
    public static List<Site_Information__c> parkingLocationList(String regionName){
        String soqlQuery = 'SELECT Id, Name FROM Site_Information__c WHERE ';
        if(regionName != 'all'){
            soqlQuery += ' Region_Val__c =: regionName AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Power Parking\' ORDER BY Name ASC';
        List<Site_Information__c> locationslist = Database.query(soqlQuery);
        system.debug('locationslist=>'+locationslist);
        return locationslist;
    }

    @AuraEnabled
    /** Get Opportunity List */
    public static List <Opportunity> getOppList(Integer offsetRecords, String stageName, String locVal, String locRegion, String locBays, String locType,String searchVal) {
        system.debug(stageName +'=='+ locVal +'=='+ locRegion +'--'+locBays);
        String soqlQuery = 'SELECT Id, Name, AccountId, Account.Name, Contact__c, Contact__r.Name, Contact__r.Email, Contact__r.Phone, StageName, Parking_Location__c,  Parking_Location__r.Name, Parking_Location__r.Region_Val__c, Parking_Location__r.Total_Bays__c FROm Opportunity WHERE';
        if(stageName != 'all'){
            soqlQuery += ' StageName =: stageName AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(locRegion != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: locRegion AND';
        }
        if(locBays != 'all'){
            if(locBays == 'Less than 50'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 50 AND';
            }
            else if(locBays == 'Less than 100'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 100 AND';
            }
            else if(locBays == 'Less than 200'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 200 AND';
            }
            else if(locBays == 'Less than 500'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 500 AND';
            }
            else if(locBays == 'Greater than 500'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c >= 500 AND';
            }    
        }
        /**
        if(locBays != 'all'){
            if(locBays == 'Less than 50'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c < 50 AND';
            }
            else if(locBays == 'Less than 100'){
                soqlQuery += ' (Parking_Location__r.Total_Bays__c >= 51 && Parking_Location__r.Total_Bays__c < 100) AND';
            }
            else if(locBays == 'Less than 200'){
                soqlQuery += ' (Parking_Location__r.Total_Bays__c >= 101 && Parking_Location__r.Total_Bays__c < 200) AND';
            }
            else if(locBays == 'Less than 500'){
                soqlQuery += ' (Parking_Location__r.Total_Bays__c >= 201 && Parking_Location__r.Total_Bays__c < 500) AND';
            }
            else if(locBays == 'Greater than 500'){
                soqlQuery += ' Parking_Location__r.Total_Bays__c >= 500 AND';
            }    
        }
        */
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Account.Name LIKE :searchVal) AND';
        }
        soqlQuery += ' Tenant_Name__c = \'Power Parking\' AND RecordType.DeveloperName = \'Business_Development_Power_Parking\' ORDER BY CreatedDate desc LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Opportunity> oppList = Database.query(soqlQuery);
        system.debug('oppList=>'+oppList);
        return oppList;
    }
}
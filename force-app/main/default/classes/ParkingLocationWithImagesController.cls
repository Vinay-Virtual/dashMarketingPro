public with sharing class ParkingLocationWithImagesController {
    @AuraEnabled
    public static List<Site_Information__c> getParkingLocations(String parkingName, String searchVal, String regionVal){
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        String soqlQuery = 'SELECT Id, Name, Location_Photo__c, Parking_Location_Image__c FROM Site_Information__c WHERE ';
        if(profileName == 'Power Parking'){
            soqlQuery += ' Stage__c = \'Active Contract\' AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = '%'+searchVal+'%';
            soqlQuery += ' (Name LIKE :searchVal OR Region__c LIKE :searchVal) AND';
        }
        if(regionVal != 'all' && regionVal != '' && regionVal != null){
            if(parkingName != 'OVG Entertainment'){
                soqlQuery +=  ' Region_Val__c =: regionVal AND';
            } else {
                soqlQuery +=  ' Venue__c =: regionVal AND';
            }
            
        }
        soqlQuery += ' Tenant_Name__c =: parkingName';
        system.debug('soqlQuery=>'+soqlQuery);
        List<Site_Information__c> parLocations = Database.query(soqlQuery);
        system.debug('parLocations=>'+parLocations);
        return parLocations;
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
    public static List<String> getRegionPicklistValues(String parkingName){
        system.debug('parkingName=>'+parkingName);
        List<String> regionVal = new List<String>();
        if(parkingName == 'Power Parking'){
            List<String> powerRegion = new List<String>{'Milwaukee','Raleigh','Durham','Baltimore','Houston','Zebulon','Atlanta','East Meadow','Minneapolis','Harrisburg','Philadelphia'};
            regionVal.addAll(powerRegion);
        } else if(parkingName == 'Bex Parking'){
            List<String> bexRegion = new List<String>{'Mclean','Austin','Philadelphia'};
            regionVal.addAll(bexRegion);
        }
        else if(parkingName == 'Olympia Parking'){
            List<String> olympiaRegion = new List<String>{'Detroit'};
            regionVal.addAll(olympiaRegion);
        }
        else if(parkingName == 'Legacy Parking'){
            List<String> legacyRegion = new List<String>{'Chicago','Miami','Atlanta'};
            regionVal.addAll(legacyRegion);
        }
        else if(parkingName == 'Interstate Parking'){
            List<String> interstateRegion = new List<String>{'Milwaukee'};
            regionVal.addAll(interstateRegion);
        }
        else if(parkingName == 'Select Garage'){
            List<String> garageRegion = new List<String>{'New York'};
            regionVal.addAll(garageRegion);
        }
        system.debug('regionVal==>'+regionVal);
        return regionVal;
    }

    @AuraEnabled
    public static List<Venue__c> getVenueList(){
        return [SELECT Id, Name FROM Venue__c WHERE Tenant_Name__c  = 'OVG Entertainment' ORDER By Name ASC];
    }

    @AuraEnabled
    public static List<Picklist_Filter__c> getFilterData(String objName, String recordType){
        return GetPicklistValuesController.getPickLists(objName, recordType);
    }
}
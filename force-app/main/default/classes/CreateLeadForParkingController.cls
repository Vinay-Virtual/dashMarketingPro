public with sharing class CreateLeadForParkingController {
    @AuraEnabled
    public static string getProfile(){
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        return profileName;
    }
    
    @AuraEnabled
    public static List<Venue__c> getVenues(String tenantName, List<String> profileToShow){
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        String soqlQuery = 'SELECT Id, Name FROM Venue__c WHERE Tenant_Name__c =: tenantName';
        if(!profileToShow.contains(profileName)){
            soqlQuery += ' AND Name =: profileName';
        }
        List<Venue__c>  venues = Database.query(soqlQuery);
        return venues;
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
    public static Map<String, String> getContactTenantName(String contactId) {
        Map<String, String> resultMap = new Map<String, String>();
        List<Contact> contData = [SELECT Tenant_Name__c, AccountId FROM Contact WHERE Id =: contactId LIMIT 1];
        if(contData.size()>0){
            String tenantName = '';
            String accountId = '';
            if(contData[0].Tenant_Name__c != null){
                tenantName = contData[0].Tenant_Name__c;
            }
            if(contData[0].AccountId != null){
                accountId = contData[0].AccountId;
            }
            resultMap.put('tenantName',tenantName);
            resultMap.put('accountId',accountId);
        }
        System.debug(resultMap);
        return resultMap;
    }

    @AuraEnabled
    public static List<Site_Information__c> getParkingLocations(String tenantName, String venue){
        String soqlQuery = 'SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c =: tenantName AND Stage__c = \'Active Contract\' ';
        if(venue != null){
            soqlQuery += ' AND Venue__c =: venue';
        }
        soqlQuery += ' ORDER BY Name ASC';
        List<Site_Information__c> locationData = Database.query(soqlQuery);
        return locationData;
    }

    @AuraEnabled
    public static Map<String, String> convertLead(String contactId,String accountId, String leadId){
        system.debug('accountId==>'+accountId);
        Map<String, String> resultMap = new Map<String, String>();
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        Database.LeadConvert leadConverter = new Database.LeadConvert();
        leadConverter.setLeadId(leadId);
        leadConverter.setConvertedStatus(convertStatus.MasterLabel);
        leadConverter.setDoNotCreateOpportunity(true);
        leadConverter.setContactId(contactId);
        leadConverter.setAccountId(accountId);
        // Perform conversion
        Database.LeadConvertResult leadConvertResult = Database.convertLead(leadConverter);
        system.debug('leadConvertResult==>'+leadConvertResult);
        if (leadConvertResult.isSuccess()) {
            resultMap.put('status','success');
            resultMap.put('message','Lead created successfully!');
        } else {
            List<Database.Error> errors = leadConvertResult.getErrors();
            for (Database.Error error : errors) {
                System.debug('Conversion Error: ' + error.getStatusCode() + ' - ' + error.getMessage());
            }
            resultMap.put('status','error');
            resultMap.put('message','Something went wrong!');
        }
        return resultMap;
    }

}
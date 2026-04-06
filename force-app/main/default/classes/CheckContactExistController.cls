public with sharing class CheckContactExistController {
    @AuraEnabled
    public static Boolean checkContactExist(String leadId){
        List<String> tenantNames =  new List<String>{'Power Parking','Olympia Parking','Bex Parking','Interstate Parking','Select Garages'};
        Boolean isContactExist = false;
        List<Lead> getLeadData = [SELECT Id, Email, Phone, Tenant_Name__c FROM Lead WHERE Tenant_Name__c IN: tenantNames AND (Email != null OR Phone != null) AND Id=:leadId];
        system.debug(getLeadData);
        if(getLeadData.size() > 0){
            system.debug(getLeadData);
            String email = getLeadData[0].Email;
            String phone = getLeadData[0].Phone;
            String tenantName = getLeadData[0].Tenant_Name__c;
            String contactField = tenantName.replace(' ','_')+'__c';
            system.debug(contactField);
            String soqlQuery = 'SELECT Id, Email, Phone, '+ contactField +' FROM Contact WHERE '+contactField+' = true AND';
            if(email != null && phone != null){
                soqlQuery += ' Email =: email OR Phone =: phone';
            } else {
                if(email != null){
                    soqlQuery += ' Email =: email';
                }
                if(phone != null){
                    soqlQuery += ' Phone =: phone';
                }
            }
            system.debug(soqlQuery);
            List<Contact> contactList = Database.query(soqlQuery);
            system.debug('contactList=>'+contactList);
            system.debug('contactList=>'+contactList.size());
            if(contactList.size() > 0){
                if(email != null && contactList[0].Email == email){
                    isContactExist = true;
                }
                if(phone != null && contactList[0].Phone == phone){
                    isContactExist = true;
                }
                
            }
        }
        system.debug(isContactExist);
        return isContactExist;
    }
}
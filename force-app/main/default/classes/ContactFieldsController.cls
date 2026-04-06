public with sharing class ContactFieldsController {
    private static string getProfile(){
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        return profileName;
    }
    @AuraEnabled
    public static List<transDataWrapper> getTransactionData(String contId) {
        String profileName = getProfile();
        system.debug('profileName==>'+profileName);
        List<transDataWrapper> transData = new List<transDataWrapper>();
        transDataWrapper otransData = new transDataWrapper();
        String lastTransDays = '';
        String lastLocation = '';
        String lastLicensePlate = '';
        String translicensePlate = '';
        Integer transDays = 0;
        String transLocation = '';
        String subslicensePlate = '';
        Integer subsDays = 0;
        String subsLocation = '';
        Date todayDate = system.today();
        system.debug('contId==>'+contId);
        List<Contact> conData = [SELECT LastName, Email, Sex__c, Age_10_yr__c, Phone, Zip_Code__c FROM Contact WHERE Id =: contId];
        system.debug('conData==>'+conData);
        for(Contact con : conData) {
            otransData.lastName = con.LastName;
            otransData.email = con.Email;
            otransData.sex = con.Sex__c;
            otransData.phone = con.Phone;
            otransData.age = con.Age_10_yr__c;
            otransData.zipCode = con.Zip_Code__c;
        }
    
        /** Mobile Transaction for All Parking */
        String soqlQuery = 'SELECT ID, Contact__c, Transaction_Date__c, Vehicle_Plate__c, Tenant_Name__c,Parking_Location__r.Name FROM Mobile_Transaction2__c WHERE Contact__c =: contId';
        if(profileName != 'System Administrator'){
            soqlQuery += ' AND Tenant_Name__c =: profileName';
        }
        soqlQuery += ' ORDER BY Transaction_Date__c DESC LIMIT 1';
        List<Mobile_Transaction2__c> mobTrans = Database.query(soqlQuery);
        system.debug('mobTrans==>'+mobTrans);
        if(mobTrans.size() > 0){
            for(Mobile_Transaction2__c trans : mobTrans) {
                translicensePlate = trans.Vehicle_Plate__c;
                transLocation = trans.Parking_Location__r.Name;
                transDays =trans.Transaction_Date__c.daysBetween(todayDate);
            }        
        }
        system.debug('transDays==>'+transDays);
        /** Maxio Ab Subscription for Power Parking only */
        List<CHRGFYNG__Chargify_transaction__c> ccst = new List<CHRGFYNG__Chargify_transaction__c>();
        if(profileName == 'System Administrator' || profileName == 'Power Parking') {
            ccst = [SELECT Id, CHRGFYNG__Chargify_subscription__c, CHRGFYNG__Transaction_created_at__c,Parking_Location__r.Name,Monthly_Plate__c FROM CHRGFYNG__Chargify_transaction__c WHERE CHRGFYNG__Contact__c =: contId ORDER BY CHRGFYNG__Transaction_created_at__c DESC LIMIT 1];
            if(ccst.size() > 0){
                for(CHRGFYNG__Chargify_transaction__c cc:ccst){
                    subslicensePlate = cc.Monthly_Plate__c;
                    subsLocation = cc.Parking_Location__r.Name;
                    Date tranDate = (cc.CHRGFYNG__Transaction_created_at__c).date();
                    subsDays = tranDate.daysBetween(todayDate);
                }
            }
        }
        /**Mobile Tran exist and days less than Subs */
        if(mobTrans.size() > 0 && ccst.size() >0){
            if(transDays <= subsDays){
                lastTransDays = String.valueOf(transDays);
                lastLocation = transLocation;
                lastLicensePlate = translicensePlate;
            } else if(subsDays < transDays){
                lastTransDays = String.valueOf(subsDays);
                lastLocation = subsLocation;
                lastLicensePlate = subslicensePlate;
            }
        }
        else if(mobTrans.size() > 0){
            lastTransDays = String.valueOf(transDays);
            lastLocation = transLocation;
            lastLicensePlate = translicensePlate;
        }
        else if(ccst.size() > 0){
            lastTransDays = String.valueOf(subsDays);
            lastLocation = subsLocation;
            lastLicensePlate = subslicensePlate;
        }

        
        //Date endDate = system.today()- 5;
        otransData.lastTransDays = lastTransDays;
        otransData.lastLocation = lastLocation;
        otransData.licensePlate = lastLicensePlate;
        transData.add(otransData);
        system.debug('transData==>'+transData);
        return transData;
    }

    /*wrapper class to store details*/ 
    public class transDataWrapper {
        @AuraEnabled public String lastName{get;set;}
        @AuraEnabled public String email{get;set;}
        @AuraEnabled public String sex{get;set;}
        @AuraEnabled public String phone{get;set;}
        @AuraEnabled public String age{get;set;}
        @AuraEnabled public String zipCode{get;set;}
        @AuraEnabled public String lastTransDays{get;set;}
        @AuraEnabled public String lastLocation{get;set;}
        @AuraEnabled public String licensePlate{get;set;}
    }
}
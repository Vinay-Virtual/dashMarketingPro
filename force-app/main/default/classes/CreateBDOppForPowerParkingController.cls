public with sharing class CreateBDOppForPowerParkingController {
    @AuraEnabled
    public static String getObjectRecordTypes(String objectApiName, String devName) {
        List<RecordType> recType =  [SELECT Id FROM RecordType WHERE SObjectType = :objectApiName AND DeveloperName =: devName];
        String recId = '';
        if(recType.size()>0){
            recId = recType[0].Id;
        }
        return recId;
    }
}
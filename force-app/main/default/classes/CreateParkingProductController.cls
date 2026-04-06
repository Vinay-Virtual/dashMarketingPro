public with sharing class CreateParkingProductController {
    @AuraEnabled
    public static List<RecordType> getObjectRecordTypes(String objectApiName, String parkingType) {
        return [SELECT Id, Name, DeveloperName FROM RecordType WHERE SObjectType = :objectApiName AND DeveloperName LIKE: parkingType+'%'];
    }
}
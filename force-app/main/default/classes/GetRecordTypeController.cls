public with sharing class GetRecordTypeController {
    /*** Get Record Type Id */
    public static String getRecordTypeId(String objectName, String devName){
        String recordTypeId = '';
        List<RecordType> getRecordType = [SELECT Id, Name, DeveloperName FROM RecordType WHERE SObjectType =:objectName AND DeveloperName =: devName];
        if(getRecordType.size()>0){
            recordTypeId = getRecordType[0].Id;
        }
        return recordTypeId;
    }
}
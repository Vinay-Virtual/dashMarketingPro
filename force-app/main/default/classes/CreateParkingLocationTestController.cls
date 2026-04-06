@isTest
public with sharing class CreateParkingLocationTestController {
    @isTest
    public static void testChangePasswordController() {
        CreateParkingLocationController.getObjectRecordTypes('Site_Information__c','Power_Parking');
    }
}
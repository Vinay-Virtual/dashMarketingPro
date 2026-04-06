@isTest
public with sharing class CreateBDOppForPowerParkingTestController {
    @isTest
    public static void testChangePasswordController() {
        CreateBDOppForPowerParkingController.getObjectRecordTypes('Opportunity','Business_Development_Power_Parking');
    }
}
@IsTest
public with sharing class ParkingLocationWithImagesTestController {
    @isTest
    static void locationTest() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Power Parking';
        SI.Region_Val__c = 'Milwaukee';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Site_Information__c SI1 = new Site_Information__c();
        SI1.Name = 'Test 2';
        SI1.Type_of_Tenant_Data__c = 'Parking';
        SI1.Tenant_Name__c = 'Bex Parking';
        SI1.Region_Val__c = 'New York';
        SI1.Stage__c = 'Active Contract';
        INSERT SI1;

        ParkingLocationWithImagesController.getParkingLocations('Bex Parking','Test 1','all');
        ParkingLocationWithImagesController.getParkingLocations('Bex Parking','Test 1','Milwaukee');
        ParkingLocationWithImagesController.getParkingLocations('Power Parking','Test 2','all');
        ParkingLocationWithImagesController.getParkingLocations('Power Parking','Test 2','New York');
        ParkingLocationWithImagesController.getRegionPicklistValues('Power Parking');
        ParkingLocationWithImagesController.getRegionPicklistValues('Bex Parking');
        ParkingLocationWithImagesController.getRegionPicklistValues('Olympia Parking');
        ParkingLocationWithImagesController.getRegionPicklistValues('Legacy Parking');
        ParkingLocationWithImagesController.getRegionPicklistValues('Interstate Parking');
        ParkingLocationWithImagesController.getRegionPicklistValues('Select Garage');
        ParkingLocationWithImagesController.getObjectRecordTypes('Site_Information__c','Riverside');
        ParkingLocationWithImagesController.getVenueList();
        ParkingLocationWithImagesController.getFilterData('Parking Location','Power Parking');
        ParkingLocationWithImagesController.getFilterData('Parking Location','Olympia Parking');
    }
}
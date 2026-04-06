@isTest
public class CreateParkingProductTestController {
    @isTest
    static void testsubProducts(){
        CreateParkingProductController.getObjectRecordTypes('Parking_Product__c','Bex');
        CreateParkingProductController.getObjectRecordTypes('Parking_Product__c','Power');
    }
}
@isTest
public with sharing class CustomerListBexParkingControllerTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='BEX Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'BEX Parking';
        con1.Power_Parking__c = true;
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'BEX Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Parking_Price_Book__c fpb = new Parking_Price_Book__c();
        fpb.Name = 'Test Book';
        fpb.Parking_Location__c = SI.Id;
        fpb.Tenant_Type__c = 'Parking';
        fpb.Tenant_Name__c = 'Bex Parking';
        fpb.isActive__c = true;
        INSERT fpb;

        RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Bex_Monthly_Rate' LIMIT 1];
 
        Parking_Product__c fp = new Parking_Product__c();
        fp.Name = 'Pr 1';
        fp.RecordTypeId = rt.Id;
        fp.Price__c = 11;
        fp.Parking_Price_Book__c = fpb.Id;
        fp.Active__c = true;
        fp.Tenant_Type__c = 'Parking';
        fp.Tenant_Name__c = 'Bex Parking';
        INSERT fp;

        RecordType rt2 = [SELECT Id FROM RecordType WHERE DeveloperName = 'Bex_Promo_Code' LIMIT 1];

        Parking_Product__c fp2 = new Parking_Product__c();
        fp2.Name = 'Pr 1';
        fp2.RecordTypeId = rt2.Id;
        fp2.Price__c = 113;
        fp2.Parking_Price_Book__c = fpb.Id;
        fp2.Active__c = true;
        fp2.Tenant_Type__c = 'Parking';
        fp2.Tenant_Name__c = 'Bex Parking';
        INSERT fp2;

        List<Parking_Monthly_Subscription__c> mobSubs = new List<Parking_Monthly_Subscription__c>();
        mobSubs.add(new Parking_Monthly_Subscription__c(Contact__c = con1.Id, Start_Date__c = System.today(), Tenant_Type__c = 'Parking', Tenant_Name__c = 'Bex Parking', Parking_Location__c = SI.Id, Status__c =  'Active'));
        INSERT mobSubs;

        RecordType rt3 = [SELECT Id,SobjectType FROM RecordType  WHERE DeveloperName = 'Bex_Parking' AND SobjectType = 'Monthly_Subscription_Component__c'];

        Monthly_Subscription_Component__c mc = new Monthly_Subscription_Component__c();
        mc.Name__c = 'Test Monthly Component';
        mc.Quantity__c = 1;
        mc.Parking_Price_Book__c = fpb.Id;
        mc.Parking_Product__c = fp.Id;
        mc.Monthly_Rate__c = fp.Id;
        mc.RecordTypeId = rt3.Id;
        mc.Parking_Monthly_Subscription__c = mobSubs[0].Id;
        mc.Price_Per_Product__c = 1000;
       INSERT mc;
    }
	@isTest
    static void customerListTest(){
        Test.startTest();
        CustomerListBexParkingController.parkingLocationList();
        CustomerListBexParkingController.productsList();
        CustomerListBexParkingController.getContactList(0,'all','all','all','11 Test');
        CustomerListBexParkingController.getContactList(0,'active','Test 1','Pro 1','11 Test');
        CustomerListBexParkingController.countTotalContactList('active','all','Pro 1','11 Test');
        CustomerListBexParkingController.countTotalContactList('active','Test 1','Pro 1','11 Test');
        Test.stopTest();
    }
}
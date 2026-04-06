@isTest
public with sharing class CustomerListOVGEntControllerTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='OVG Entertainment';
        account.Type_of_Tenant_Data__c='Venue';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Venue';
        con1.Tenant_Name__c = 'OVG Entertainment';
        con1.Power_Parking__c = true;
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Venue';
        SI.Tenant_Name__c = 'OVG Entertainment';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        RecordType priceRecordType = [SELECT Id FROM RecordType WHERE DeveloperName = 'OVG_Entertainment' AND  SobjectType = 'Parking_Price_Book__c' LIMIT 1];

        Parking_Price_Book__c fpb = new Parking_Price_Book__c();
        fpb.RecordTypeId = priceRecordType.Id;
        fpb.Name = 'Test Book';
        fpb.Parking_Location__c = SI.Id;
        fpb.Tenant_Type__c = 'Venue';
        fpb.Tenant_Name__c = 'OVG Entertainment';
        fpb.isActive__c = true;
        INSERT fpb;

        RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'OVG_Monthly_Rate' AND  SobjectType = 'Parking_Product__c' LIMIT 1];
 
        Parking_Product__c fp = new Parking_Product__c();
        fp.Name = 'Pr 1';
        fp.RecordTypeId = rt.Id;
        fp.Price__c = 11;
        fp.Parking_Price_Book__c = fpb.Id;
        fp.Active__c = true;
        fp.Tenant_Type__c = 'Venue';
        fp.Tenant_Name__c = 'OVG Entertainment';
        INSERT fp;

        RecordType rt2 = [SELECT Id FROM RecordType WHERE DeveloperName = 'OVG_Promo_Code' AND  SobjectType = 'Parking_Product__c' LIMIT 1];

        Parking_Product__c fp2 = new Parking_Product__c();
        fp2.Name = 'Pr 1';
        fp2.RecordTypeId = rt2.Id;
        fp2.Price__c = 113;
        fp2.Parking_Price_Book__c = fpb.Id;
        fp2.Active__c = true;
        fp2.Tenant_Type__c = 'Venue';
        fp2.Tenant_Name__c = 'OVG Entertainment';
        INSERT fp2;

        RecordType mrt = [SELECT Id FROM RecordType WHERE DeveloperName = 'OVG_Entertainment' AND  SobjectType = 'Parking_Monthly_Subscription__c' LIMIT 1];

        List<Parking_Monthly_Subscription__c> mobSubs = new List<Parking_Monthly_Subscription__c>();
        mobSubs.add(new Parking_Monthly_Subscription__c(RecordTypeId = mrt.Id, Contact__c = con1.Id, Start_Date__c = System.today(), Tenant_Type__c = 'Venue', Tenant_Name__c = 'OVG Entertainment', Parking_Location__c = SI.Id, Status__c =  'Active'));
        INSERT mobSubs;

        RecordType rt3 = [SELECT Id,SobjectType FROM RecordType  WHERE DeveloperName = 'OVG_Entertainment' AND SobjectType = 'Monthly_Subscription_Component__c'];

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
        CustomerListOVGEntertaimentController.parkingLocationList();
        CustomerListOVGEntertaimentController.productsList();
        CustomerListOVGEntertaimentController.getContactList(0,'all','all','all','11 Test');
        CustomerListOVGEntertaimentController.getContactList(0,'active','Test 1','Pro 1','11 Test');
        CustomerListOVGEntertaimentController.countTotalContactList('active','all','Pro 1','11 Test');
        CustomerListOVGEntertaimentController.countTotalContactList('active','Test 1','Pro 1','11 Test');
        Test.stopTest();
    }
}
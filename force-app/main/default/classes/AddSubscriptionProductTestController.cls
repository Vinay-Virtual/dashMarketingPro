@isTest
public with sharing class AddSubscriptionProductTestController {
   @isTest
   static void testsubProducts(){
    Account account = new Account();
    account.Name = 'Bex Parking Customer';
    account.Tenant_Name__c='Bex Parking';
    account.Type_of_Tenant_Data__c='Parking';
    INSERT account; 

    Contact con1 = new Contact();
    con1.lastname = '11 Test 11';
    con1.email = 'con11@test.com';
    con1.ParkIt_Id__c = '11';
    con1.accountId = account.Id;
    con1.Type_of_Tenant_Data__c = 'Parking';
    con1.Tenant_Name__c = 'Bex Parking';
    con1.Power_Parking__c = true;
    INSERT con1;
    
    Site_Information__c SI = new Site_Information__c();
    SI.Name = 'Test 1';
    SI.Type_of_Tenant_Data__c = 'Parking';
    SI.Tenant_Name__c = 'Bex Parking';
    SI.Stage__c = 'Active Contract';
    INSERT SI;

     Parking_Price_Book__c fpb = new Parking_Price_Book__c();
     fpb.Name = 'Test Book';
     fpb.Parking_Location__c = SI.Id;
     fpb.Tenant_Type__c = 'Parking';
     fpb.Tenant_Name__c = 'Bex Parking';
     fpb.isActive__c = true;
     INSERT fpb;

     Parking_Monthly_Subscription__c fms = new Parking_Monthly_Subscription__c();
        fms.Contact__c = con1.Id;
        fms.Start_Date__c = System.today();
     fms.Tenant_Type__c = 'Parking';
     fms.Tenant_Name__c = 'Bex Parking';
     fms.Parking_Location__c = SI.Id;
     fms.Status__c =  'Active';
     INSERT fms;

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

    Test.startTest();
        AddSubscriptionProductController.getPriceBookList(fms.Id);
        AddSubscriptionProductController.getProductList(fpb.Id);
        AddSubscriptionProductController.getProductList(fp2.Id);
        AddSubscriptionProductController.getMonthlySubsList();
    Test.stopTest();
   }
}
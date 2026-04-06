@isTest
public class CreateMonthlySubscriptionInvoiceTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'BEX Customers';
        account.Tenant_Name__c='BEX Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Stage__c = 'Active Contract';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Bex Parking';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'b1@test.com';
        contacts1.Tenant_Name__c = 'BEX Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='b 1';
        contacts1.AccountId=account.Id;
        contacts1.Bex_Parking__c = false;
        INSERT contacts1;
        
        Parking_Price_Book__c fpb = new Parking_Price_Book__c();
        fpb.Name = 'Test Book';
        fpb.Parking_Location__c = pl.Id;
        fpb.Tenant_Type__c = 'Parking';
        fpb.Tenant_Name__c = 'Bex Parking';
        fpb.isActive__c = true;
        INSERT fpb;

        Parking_Monthly_Subscription__c pms = new Parking_Monthly_Subscription__c();
        pms.Contact__c = contacts1.Id;
        pms.Parking_Location__c = pl.Id;
        pms.Start_Date__c = System.today();
        pms.Tenant_Type__c = 'Parking';
        pms.Tenant_Name__c = 'Bex Parking';
        pms.Status__c =  'Active';
        INSERT pms;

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

        RecordType rt3 = [SELECT Id,SobjectType FROM RecordType  WHERE DeveloperName = 'Bex_Parking' AND SobjectType = 'Monthly_Subscription_Component__c'];

        Monthly_Subscription_Component__c mc = new Monthly_Subscription_Component__c();
        mc.Name__c = 'Test Monthly Component';
        mc.Quantity__c = 1;
        mc.Parking_Price_Book__c = fpb.Id;
        mc.Parking_Product__c = fp.Id;
        mc.Monthly_Rate__c = fp.Id;
        mc.RecordTypeId = rt3.Id;
        mc.Parking_Monthly_Subscription__c = pms.Id;
        mc.Start_Date__c = System.today();
        mc.End_Date__c = System.today() + 10;
        mc.Price_Per_Product__c = 1000;
       INSERT mc;

       Monthly_Subscription_Component__c mc1 = new Monthly_Subscription_Component__c();
       mc1.Name__c = 'Test 1 Monthly Component';
       mc1.Quantity__c = 2;
       mc1.Parking_Price_Book__c = fpb.Id;
       mc1.Parking_Product__c = fp.Id;
       mc1.Monthly_Rate__c = fp.Id;
       mc1.RecordTypeId = rt3.Id;
       mc1.Parking_Monthly_Subscription__c = pms.Id;
       mc1.Start_Date__c = System.today();
       mc1.Price_Per_Product__c = 1000;
       INSERT mc1;
    }

    @isTest
    static void subsInvoiceTest(){
        Test.startTest();
        String jobId = System.schedule('CreateMonthlySubscriptionInvoiceSchedule', '0 0 8 15 * ? *', new CreateMonthlySubscriptionInvoiceSchedule()); //15th of every month
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('CreateMonthlySubscriptionInvoiceSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
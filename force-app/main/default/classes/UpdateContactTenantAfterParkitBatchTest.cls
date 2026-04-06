@isTest
public  class UpdateContactTenantAfterParkitBatchTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Parking Customers';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'test1@test.com';
        contacts1.Tenant_Name__c = 'Olympia Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Test 1';
        contacts1.AccountId=account.Id;
        contacts1.Olympia_Parking__c = false;
        INSERT contacts1;

        Parkit_Monthly_Subscription__c pms1 = new Parkit_Monthly_Subscription__c();
        pms1.Contact__c = contacts1.Id;
        pms1.Tenant_Name__c = 'Olympia Parking';
        pms1.Tenant_Type__c = 'Parking';
        pms1.Payment_Method__c = 'Card Auto';
        pms1.Status__c = 'Active';
        pms1.Parking_Location__c = pl.Id;
        INSERT pms1;

        Contact contacts2 = new Contact();
        contacts2.Email =  'test2@test.com';
        contacts2.Tenant_Name__c = 'Olympia Parking';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='Test 2';
        contacts2.AccountId=account.Id;
        contacts2.Olympia_Parking__c = true;
        INSERT contacts2;

        Parkit_Monthly_Subscription__c pms2 = new Parkit_Monthly_Subscription__c();
        pms2.Contact__c = contacts1.Id;
        pms2.Tenant_Name__c = 'Olympia Parking';
        pms2.Tenant_Type__c = 'Parking';
        pms2.Payment_Method__c = 'Card Auto';
        pms2.Status__c = 'Active';
        pms2.Parking_Location__c = pl.Id;
        INSERT pms2;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        //UpdateContactTenantAfterParkitBatch be = new UpdateContactTenantAfterParkitBatch();
		//database.executeBatch(be);
        String jobId = System.schedule('UpdateContactTenantAfterParkitBatch', '0 0 7 * * ?', new UpdateContactTenantAfterParkitSchedule()); //At 7 AM
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateContactTenantAfterParkitBatch', cronTriggers[0].CronJobDetail.Name);
    }
}
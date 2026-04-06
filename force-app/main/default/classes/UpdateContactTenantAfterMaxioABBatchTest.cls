@isTest
public  class UpdateContactTenantAfterMaxioABBatchTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Parking Customers 1';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        account.Power_Parking__c = false;
        INSERT account;

        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 11.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;

        Contact contacts1 = new Contact();
        contacts1.Email =  'test11@test.com';
        contacts1.Tenant_Name__c = 'Power Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Test 1';
        contacts1.AccountId=account.Id;
        contacts1.Power_Parking__c = false;
        contacts1.Select_Garages__c = false;
        INSERT contacts1;

        CHRGFYNG__Chargify_subscription__c ccs1 = new CHRGFYNG__Chargify_subscription__c();
        ccs1.CHRGFYNG__Contact__c = contacts1.Id;
        ccs1.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs1.CHRGFYNG__Chargify_id__c = '1234';
        ccs1.Type_of_Tenant_Data__c = 'Parking';
        ccs1.Tenant_Name__c = 'Power Parking';
        INSERT ccs1;
        
        CHRGFYNG__Chargify_subscription__c ccs2 = new CHRGFYNG__Chargify_subscription__c();
        ccs2.CHRGFYNG__Contact__c = contacts1.Id;
        ccs2.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs2.CHRGFYNG__Chargify_id__c = '234';
        ccs1.Type_of_Tenant_Data__c = 'Parking';
        ccs1.Tenant_Name__c = 'Select Garages';
        INSERT ccs2;

        Account account1 = new Account();
        account1.Name = 'Garages Customers 1';
        account1.Tenant_Name__c='Select Garages';
        account1.Type_of_Tenant_Data__c='Parking';
        account1.Select_Garages__c = false;
        INSERT account1;

        CHRGFYNG__Chargify_site_config__c csc1 = new CHRGFYNG__Chargify_site_config__c();
        csc1.Name = 'Test 12.garage.chargify.com';
        csc1.CHRGFYNG__API_Key__c = '12345679';
        INSERT csc1;

        Contact contacts2 = new Contact();
        contacts2.Email =  'test211@test.com';
        contacts2.Tenant_Name__c = 'Select Garages';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='Test 3';
        contacts2.AccountId=account1.Id;
        contacts2.Select_Garages__c = false;
        INSERT contacts2;

        CHRGFYNG__Chargify_subscription__c ccs3 = new CHRGFYNG__Chargify_subscription__c();
        ccs3.CHRGFYNG__Contact__c = contacts2.Id;
        ccs3.CHRGFYNG__Chargify_site__c = csc1.Id;
        ccs3.CHRGFYNG__Chargify_id__c = '12345';
        ccs3.Type_of_Tenant_Data__c = 'Parking';
        ccs3.Tenant_Name__c = 'Power Parking';
        INSERT ccs3;
        
        CHRGFYNG__Chargify_subscription__c ccs4 = new CHRGFYNG__Chargify_subscription__c();
        ccs4.CHRGFYNG__Contact__c = contacts2.Id;
        ccs4.CHRGFYNG__Chargify_site__c = csc1.Id;
        ccs4.CHRGFYNG__Chargify_id__c = '2345';
        ccs4.Type_of_Tenant_Data__c = 'Parking';
        ccs4.Tenant_Name__c = 'Select Garages';
        INSERT ccs4;
        
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        // UpdateContactTenantAfterMaxioABBatch be = new UpdateContactTenantAfterMaxioABBatch();
		// database.executeBatch(be);
        String jobId = System.schedule('UpdateContactTenantAfterMaxioABBatch', '0 15 * * * ?', new UpdateContactTenantAfterMaxioABSchedule()); //Every 15 min
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateContactTenantAfterMaxioABBatch', cronTriggers[0].CronJobDetail.Name);
    }
}
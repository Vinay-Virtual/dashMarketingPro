@isTest
public class UpdateContactPowerCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Power Parking Customers';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Power Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts = new Contact();
        contacts.Email =  'App22@test.com';
        contacts.Tenant_Name__c = 'Power Parking';
        contacts.Type_of_Tenant_Data__c = 'Parking';
        contacts.Lastname='App 26';
        contacts.AccountId=account.Id;
        contacts.Power_Parking__c = false;
        INSERT contacts;
        
        
        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        mobTrans.add(new Mobile_Transaction2__c(Name='123',Account_Parker__c=account.Id, Contact__c=contacts.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='125',Account_Parker__c=account.Id, Contact__c=contacts.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;

        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 1.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;

        CHRGFYNG__Chargify_subscription__c ccs1 = new CHRGFYNG__Chargify_subscription__c();
        ccs1.CHRGFYNG__Contact__c = contacts.Id;
        ccs1.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs1.CHRGFYNG__Chargify_id__c = '1234';
        INSERT ccs1;

        CHRGFYNG__Chargify_subscription__c ccs2 = new CHRGFYNG__Chargify_subscription__c();
        ccs2.CHRGFYNG__Contact__c = contacts.Id;
        ccs2.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs2.CHRGFYNG__Chargify_id__c = '234';
        INSERT ccs2;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        //UpdateContactPowerCheckBoxBatch be = new UpdateContactPowerCheckBoxBatch();
		//database.executeBatch(be);
        String jobId = System.schedule('UpdateContactTenantsCheckBoxSchedule', '0 0 */2 * * ?', new UpdateContactTenantsCheckBoxSchedule()); //Every 2 hours
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateContactTenantsCheckBoxSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
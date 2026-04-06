@isTest
public class UpdateContactTenantsCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Mob Parking Customers';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Tenant_Name__c='Power Parking';
        pl.Type_of_Tenant_Data__c='Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'mob1@test.com';
        contacts1.Tenant_Name__c = 'Power Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Mob 1';
        contacts1.AccountId=account.Id;
        contacts1.Power_Parking__c = false;
        contacts1.Olympia_Parking__c = false;
        INSERT contacts1;
        
        Contact contacts2 = new Contact();
        contacts2.Email =  'mob2@test.com';
        contacts2.Tenant_Name__c = 'Olympia Parking';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='Mob 2';
        contacts2.AccountId=account.Id;
        contacts2.Power_Parking__c = false;
        contacts2.Olympia_Parking__c = false;
        INSERT contacts2;

        Contact contacts3 = new Contact();
        contacts3.Email =  'mob3@test.com';
        contacts3.Tenant_Name__c = 'BEX Parking';
        contacts3.Type_of_Tenant_Data__c = 'Parking';
        contacts3.Lastname='Mob 3';
        contacts3.AccountId=account.Id;
        contacts3.Power_Parking__c = false;
        contacts3.Olympia_Parking__c = false;
        contacts3.BEX_Parking__c = false;
        INSERT contacts3;
        
        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        mobTrans.add(new Mobile_Transaction2__c(Name='123',Account_Parker__c=account.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='124',Account_Parker__c=account.Id, Contact__c=contacts2.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Olympia Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='125',Account_Parker__c=account.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='126',Account_Parker__c=account.Id, Contact__c=contacts2.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Olympia Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='127',Account_Parker__c=account.Id, Contact__c=contacts3.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='BEX Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;

        Parkit_Monthly_Subscription__c pms1 = new Parkit_Monthly_Subscription__c();
        pms1.Contact__c = contacts2.Id;
        pms1.Tenant_Name__c = 'Olympia Parking';
        pms1.Tenant_Type__c = 'Parking';
        pms1.Payment_Method__c = 'Card Auto';
        pms1.Status__c = 'Active';
        pms1.Parking_Location__c = pl.Id;
        INSERT pms1;

        Parkit_Monthly_Subscription__c pms2 = new Parkit_Monthly_Subscription__c();
        pms2.Contact__c = contacts2.Id;
        pms2.Tenant_Name__c = 'Olympia Parking';
        pms2.Tenant_Type__c = 'Parking';
        pms2.Payment_Method__c = 'Card Auto';
        pms2.Status__c = 'Active';
        pms2.Parking_Location__c = pl.Id;
        INSERT pms2;

        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 1.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;

        CHRGFYNG__Chargify_subscription__c ccs1 = new CHRGFYNG__Chargify_subscription__c();
        ccs1.CHRGFYNG__Contact__c = contacts1.Id;
        ccs1.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs1.CHRGFYNG__Chargify_id__c = '1234';
        INSERT ccs1;

        CHRGFYNG__Chargify_subscription__c ccs2 = new CHRGFYNG__Chargify_subscription__c();
        ccs2.CHRGFYNG__Contact__c = contacts1.Id;
        ccs2.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs2.CHRGFYNG__Chargify_id__c = '234';
        INSERT ccs2;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        //UpdateContactTenantsCheckBoxBatch be = new UpdateContactTenantsCheckBoxBatch();
		//database.executeBatch(be);
        String jobId = System.schedule('UpdateContactTenantsCheckBoxSchedule', '0 0 */2 * * ?', new UpdateContactTenantsCheckBoxSchedule()); //Every 2 hours
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateContactTenantsCheckBoxSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
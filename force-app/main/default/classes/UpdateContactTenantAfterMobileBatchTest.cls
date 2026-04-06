@isTest
public class UpdateContactTenantAfterMobileBatchTest {
    @testSetup
    static void setup(){
        Account account1 = new Account();
        account1.Name = 'Mob1 Parking Customers';
        account1.Tenant_Name__c='Power Parking';
        account1.Type_of_Tenant_Data__c='Parking';
        account1.Power_Parking__c = false;
        INSERT account1;

        Account account2 = new Account();
        account2.Name = 'Mob2 Parking Customers';
        account2.Tenant_Name__c='Olympia Parking';
        account2.Type_of_Tenant_Data__c='Parking';
        INSERT account2;

        Account account3 = new Account();
        account3.Name = 'Mob3 Parking Customers';
        account3.Tenant_Name__c='Bex Parking';
        account3.Type_of_Tenant_Data__c='Parking';
        INSERT account3;

        Account account4 = new Account();
        account4.Name = 'Mob Parking Customers';
        account4.Tenant_Name__c='Interstate Parking';
        account4.Type_of_Tenant_Data__c='Parking';
        INSERT account4;

        Account account5 = new Account();
        account5.Name = 'Mob5 Parking Customers';
        account5.Tenant_Name__c='Legacy Parking';
        account5.Type_of_Tenant_Data__c='Parking';
        INSERT account5;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Type_of_Tenant_Data__c='Parking';
        pl.Tenant_Name__c='Interstate Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'mob1@test.com';
        contacts1.Tenant_Name__c = 'Power Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Mob 1';
        contacts1.AccountId=account1.Id;
        contacts1.Power_Parking__c = false;
        contacts1.Olympia_Parking__c = false;
        INSERT contacts1;
        
        Contact contacts2 = new Contact();
        contacts2.Email =  'mob2@test.com';
        contacts2.Tenant_Name__c = 'Olympia Parking';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='Mob 2';
        contacts2.AccountId=account2.Id;
        contacts2.Power_Parking__c = false;
        contacts2.Olympia_Parking__c = false;
        INSERT contacts2;

        Contact contacts3 = new Contact();
        contacts3.Email =  'mob3@test.com';
        contacts3.Tenant_Name__c = 'BEX Parking';
        contacts3.Type_of_Tenant_Data__c = 'Parking';
        contacts3.Lastname='Mob 3';
        contacts3.AccountId=account3.Id;
        contacts3.Power_Parking__c = false;
        contacts3.Olympia_Parking__c = false;
        contacts3.BEX_Parking__c = false;
        INSERT contacts3;

        Contact contacts4 = new Contact();
        contacts4.Email =  'mob4@test.com';
        contacts4.Tenant_Name__c = 'Interstate Parking';
        contacts4.Type_of_Tenant_Data__c = 'Parking';
        contacts4.Lastname='Mob 4';
        contacts4.AccountId=account4.Id;
        contacts4.Power_Parking__c = false;
        contacts4.Olympia_Parking__c = false;
        contacts4.BEX_Parking__c = false;
        contacts4.Interstate_Parking__c = false;
        INSERT contacts4;
        
        Contact contacts5 = new Contact();
        contacts5.Email =  'mob5@test.com';
        contacts5.Tenant_Name__c = 'Power Parking';
        contacts5.Type_of_Tenant_Data__c = 'Parking';
        contacts5.Lastname='Mob 5';
        contacts5.AccountId=account1.Id;
        contacts5.Power_Parking__c = true;
        contacts5.Olympia_Parking__c = false;
        INSERT contacts5;

        Contact contacts6 = new Contact();
        contacts6.Email =  'mob6@test.com';
        contacts6.Tenant_Name__c = 'Legacy Parking';
        contacts6.Type_of_Tenant_Data__c = 'Parking';
        contacts6.Lastname='Mob 6';
        contacts6.AccountId=account5.Id;
        contacts6.Legacy_Parking__c = false;
        INSERT contacts6;

        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        mobTrans.add(new Mobile_Transaction2__c(Name='123',Account_Parker__c=account1.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='124',Account_Parker__c=account2.Id, Contact__c=contacts2.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Olympia Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='125',Account_Parker__c=account1.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='126',Account_Parker__c=account2.Id, Contact__c=contacts2.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Olympia Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='127',Account_Parker__c=account3.Id, Contact__c=contacts3.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='BEX Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='128',Account_Parker__c=account4.Id, Contact__c=contacts4.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Interstate Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='129',Account_Parker__c=account1.Id, Contact__c=contacts5.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Power Parking',Parking_Location__c=pl.Id));
        mobTrans.add(new Mobile_Transaction2__c(Name='1290',Account_Parker__c=account5.Id, Contact__c=contacts6.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Legacy Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        //UpdateContactTenantAfterMobileTrsnsBatch be = new UpdateContactTenantAfterMobileTrsnsBatch();
		//database.executeBatch(be);
        String jobId = System.schedule('UpdateContactTenantAfterMobileSchedule', '0 0 5 * * ?', new UpdateContactTenantAfterMobileSchedule()); //AT 5 AM daily
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateContactTenantAfterMobileSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
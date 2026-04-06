@isTest
public with sharing class ConvertLeadForMobileTransactionBatchTest {
    @testSetup
    static void setup(){
        
    }

    @isTest
    static void convertLead(){
        Account account1 = new Account();
        account1.Name = 'Mob1 Trans Customers';
        account1.Tenant_Name__c='Legacy Parking';
        account1.Type_of_Tenant_Data__c='Parking';
        account1.Legacy_Parking__c = true;
        INSERT account1;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Type_of_Tenant_Data__c='Parking';
        pl.Tenant_Name__c='Legacy Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact con = new Contact();
        con.Email = 'mob11@test.com';
        con.Phone = '1234567890';
        //con1.MobilePhone =  '4567832';
        con.Tenant_Name__c = 'Legacy Parking';
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Lastname='Mob 1';
        con.AccountId=account1.Id;
        con.Legacy_Parking__c = true;
        INSERT con;

        Contact con1 = new Contact();
        con1.Email = 'mob1@test.com';
        con1.Phone = '1234567890';
        //con1.MobilePhone =  '4567832';
        con1.Tenant_Name__c = 'Legacy Parking';
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Lastname='Mob 1';
        con1.AccountId=account1.Id;
        con1.Legacy_Parking__c = true;
        INSERT con1;
        
        Contact con2 = new Contact();
        con2.Email =  'mob2@test.com';
        con2.Phone =  '2345678901';
        con2.Tenant_Name__c = 'Legacy Parking';
        con2.Type_of_Tenant_Data__c = 'Parking';
        con2.Lastname='Mob 2';
        con2.AccountId=account1.Id;
        con2.Legacy_Parking__c = true;
        INSERT con2;
        
        Contact con3 = new Contact();
        con3.Email =  'mob3@test.com';
        con3.MobilePhone =  '3456789012';
        con3.Tenant_Name__c = 'Legacy Parking';
        con3.Type_of_Tenant_Data__c = 'Parking';
        con3.Lastname='Mob 3';
        con3.AccountId=account1.Id;
        con3.Legacy_Parking__c = true;
        INSERT con3;

        Mobile_Transaction2__c mobTrans = new Mobile_Transaction2__c();
        mobTrans.Contact__c = con.Id;
        mobTrans.Name = 'mob trans 11';
        mobTrans.Parking_Location__c = pl.Id;
        mobTrans.Event_Name__c = 'Test Event';
        mobTrans.Transaction_Date__c = System.today();
        mobTrans.Paid_Amount__c = 12;
        mobTrans.Start_Time__c = System.today() + 10;
        mobTrans.Type_of_Tenant_Data__c = 'Parking';
        mobTrans.Tenant_Name__c = 'Legacy Parking';
        mobTrans.Monthly__c = true;
        INSERT mobTrans;

        Mobile_Transaction2__c mobTrans1 = new Mobile_Transaction2__c();
        mobTrans1.Contact__c = con1.Id;
        mobTrans1.Name = 'mob trans 1';
        mobTrans1.Parking_Location__c = pl.Id;
        mobTrans1.Event_Name__c = 'Test Event';
        mobTrans1.Transaction_Date__c = System.today();
        mobTrans1.Paid_Amount__c = 12;
        mobTrans1.Start_Time__c = System.today() + 10;
        mobTrans1.Type_of_Tenant_Data__c = 'Parking';
        mobTrans1.Tenant_Name__c = 'Legacy Parking';
        mobTrans1.Monthly__c = true;
        INSERT mobTrans1;
        
        Mobile_Transaction2__c mobTrans2 = new Mobile_Transaction2__c();
        mobTrans2.Contact__c = con2.Id;
        mobTrans2.Name = 'mob trans 2';
        mobTrans2.Parking_Location__c = pl.Id;
        mobTrans2.Event_Name__c = 'Test Event';
        mobTrans2.Transaction_Date__c = System.today();
        mobTrans2.Paid_Amount__c = 12;
        mobTrans2.Start_Time__c = System.today() + 10;
        mobTrans2.Type_of_Tenant_Data__c = 'Parking';
        mobTrans2.Tenant_Name__c = 'Legacy Parking';
        mobTrans2.Monthly__c = true;
        INSERT mobTrans2;
		
        Mobile_Transaction2__c mobTrans3 = new Mobile_Transaction2__c();
        mobTrans3.Contact__c = con3.Id;
        mobTrans3.Name = 'mob trans 3';
        mobTrans3.Parking_Location__c = pl.Id;
        mobTrans3.Event_Name__c = 'Test Event';
        mobTrans3.Transaction_Date__c = System.today();
        mobTrans3.Paid_Amount__c = 12;
        mobTrans3.Start_Time__c = System.today() + 10;
        mobTrans3.Type_of_Tenant_Data__c = 'Parking';
        mobTrans3.Tenant_Name__c = 'Legacy Parking';
        mobTrans3.Monthly__c = true;
        INSERT mobTrans3;
        
        Lead ld = new Lead();
        ld.Secondary_Email__c = 'mob11@test.com';
        ld.FirstName = 'Test 11';
        ld.LastName = 'Last';
        ld.Company = 'Test Com';
        ld.Status = 'New';
        ld.LeadSource = 'Other';
        ld.Type_of_Tenant_Data__c = 'Parking';
        ld.Tenant_Name__c = 'Legacy Parking';
        INSERT ld;

        Lead ld1 = new Lead();
        ld1.Email = 'mob1@test.com';
        ld1.Phone =  '1234567890';
        ld1.FirstName = 'Test 1';
        ld1.LastName = 'Last';
        ld1.Company = 'Test Com';
        ld1.Status = 'New';
        ld1.LeadSource = 'Other';
        ld1.Type_of_Tenant_Data__c = 'Parking';
        ld1.Tenant_Name__c = 'Legacy Parking';
        INSERT ld1;

        Lead ld2 = new Lead();
        ld2.Phone =  '2345678901';
        ld2.FirstName = 'Test 2';
        ld2.LastName = 'Last';
        ld2.Company = 'Test Com';
        ld2.Status = 'New';
        ld2.LeadSource = 'Other';
        ld2.Type_of_Tenant_Data__c = 'Parking';
        ld2.Tenant_Name__c = 'Legacy Parking';
        INSERT ld2;
	
        Lead ld3 = new Lead();
        ld3.MobilePhone =  '3456789012';
        ld3.FirstName = 'Test 3';
        ld3.LastName = 'Last';
        ld3.Company = 'Test Com';
        ld3.Status = 'New';
        ld3.LeadSource = 'Other';
        ld3.Type_of_Tenant_Data__c = 'Parking';
        ld3.Tenant_Name__c = 'Legacy Parking';
        INSERT ld3;
        
        Test.startTest();
        //UpdateContactTenantAfterMobileTrsnsBatch be = new UpdateContactTenantAfterMobileTrsnsBatch();
		//database.executeBatch(be);
        String jobId = System.schedule('ConvertLeadForMobileTransactionSchedule: at 6 AM', '0 0 6 * * ?', new ConvertLeadForMobileTransactionSchedule()); //AT 6 AM daily
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        //System.assertEquals('ConvertLeadForMobileTransactionSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
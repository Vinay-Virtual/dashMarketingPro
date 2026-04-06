@isTest
public class dontSynToTrueForBlankConEmailBatchTest {
    @testSetup
    static void setup(){
        Account acc = new Account();
        acc.Name = 'Acc1';
        acc.Tenant_Name__c='Olympia Parking';
        acc.Type_of_Tenant_Data__c='Parking';
        INSERT acc;

        Contact con = new Contact();
        con.LastName = 'Test';
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Tenant_Name__c = 'Olympia Parking';
        con.AccountId = acc.Id;
        INSERT con;
    }

    @isTest
    static void updateContact(){
        Test.startTest();
        String jobId = System.schedule('dontSynToTrueSchedule: At 11 AM Daily', '0 0 11 * * ?', new dontSynToTrueSchedule());
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        // Assert that the job is scheduled as expected
        System.assertEquals(1, cronTriggers.size());
        //System.assertEquals('dontSynToTrueSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
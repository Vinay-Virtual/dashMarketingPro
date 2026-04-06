@isTest
public  class UpdateLeadStatusAfter35DaysBatchTest {
    @testSetup
    static void setup(){
        Lead lead1 = new Lead();
        lead1.Email = 'test1@tester.com';
        lead1.FirstName = 'Test 1';
        lead1.LastName = 'Last';
        lead1.Company = 'Test Com';
        lead1.Status = 'New';
        lead1.LeadSource = 'Other';
        lead1.Type_of_Tenant_Data__c = 'Parking';
        lead1.Tenant_Name__c = 'Power Parking';
        INSERT lead1;

        Lead lead2 = new Lead();
        lead2.Phone = '11111111';
        lead2.FirstName = 'Test 1';
        lead2.LastName = 'Last';
        lead2.Company = 'Test Com';
        lead2.Status = 'Dormant';
        lead2.LeadSource = 'Other';
        lead2.Type_of_Tenant_Data__c = 'Parking';
        lead2.Tenant_Name__c = 'Power Parking';
        INSERT lead2;
    }
    @isTest
    static void updateLeadStatus(){
        Test.startTest();
        String jobId = System.schedule('UpdateLeadStatusAfter35DaysSchedule', '0 0 10 * * ?', new UpdateLeadStatusAfter35DaysSchedule()); //10 Am Daily
        System.assertNotEquals(null, jobId);
        Test.stopTest();
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(1, cronTriggers.size());
        System.assertEquals('UpdateLeadStatusAfter35DaysSchedule', cronTriggers[0].CronJobDetail.Name);
    }
}
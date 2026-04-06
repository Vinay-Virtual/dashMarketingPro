@isTest
public with sharing class RelatedLeadListOnContactTestController {
    @isTest
    static void leadListTest(){
        // Insert a test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact con = new Contact();
        con.FirstName = 'Con 1';
        con.LastName = 'test';
        con.AccountId = testAccount.Id;
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Tenant_Name__c = 'Bex Parking';
        insert con;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Bex Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Lead lead = new Lead();
        lead.Email = 'test1@tester.com';
        lead.FirstName = 'Test 1';
        lead.LastName = 'Last';
        lead.Company = 'Test Com';
        lead.Parking_Location__c = SI.Id;
        lead.LeadSource = '';
        lead.Status = 'New';
        lead.LeadSource = 'Other';
        lead.Type_of_Tenant_Data__c = 'Parking';
        lead.Tenant_Name__c = 'Bex Parking';
        INSERT lead;

        // Convert the Lead into a Contact
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(lead.Id);
        lc.setAccountId(testAccount.Id);
        lc.setDoNotCreateOpportunity(true);
        lc.setContactId(con.Id);
        lc.setConvertedStatus('Qualified');
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        Database.LeadConvertResult lcr = Database.convertLead(lc);

        Test.startTest();
        RelatedLeadListOnContactController.countTotalLeadList(lcr.getContactId());
        RelatedLeadListOnContactController.getLeadList(0,lcr.getContactId());
        Test.stopTest();
    }
}
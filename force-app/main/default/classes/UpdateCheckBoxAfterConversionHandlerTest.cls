@isTest
public with sharing class UpdateCheckBoxAfterConversionHandlerTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Olympia Parking Customer';
        account.Tenant_Name__c='Olympia Parking';
        account.Type_of_Tenant_Data__c='Parking';
        account.Olympia_Parking__c = true;
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Olympia Parking';
        con1.Olympia_Parking__c = true;
        INSERT con1;

        Lead ld1 = new Lead();
        ld1.LastName = 'LTest 11';
        ld1.Email = 'lead11@test.com';
        ld1.Company = 'LTest 11';
        ld1.Type_of_Tenant_Data__c = 'Parking';
        ld1.Tenant_Name__c = 'Power Parking';
        INSERT ld1;

        database.leadConvert lc = new database.leadConvert();
        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setLeadId(ld1.id);
        lc.setConvertedStatus(convertStatus.MasterLabel);
        lc.setDoNotCreateOpportunity(TRUE);
        lc.setContactId(con1.Id);
        lc.setAccountId(account.Id);
        Database.LeadConvertResult lcr = Database.convertLead(lc);
    }

     @isTest
    static void updateCheckBoxesTest() {
        List<Lead> leadDetails = [SELECT Id, Name, Email, Type_of_Tenant_Data__c, Tenant_Name__c, isConverted, ConvertedAccountId, ConvertedContactId FROM Lead WHERE Email = 'lead11@test.com'];
        UpdateCheckBoxAfterConversionHandler.updateCheckBoxes(leadDetails);
    }
}
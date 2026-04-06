@isTest
public with sharing class CreateLeadForParkingTestController {
    @isTest
    static void createleadtest() {
        Account acc = new Account();
        acc.Name = 'lead Test';
        INSERT acc;

        Contact con1 = new Contact();
        con1.FirstName = 'First 1';
        con1.LastName = 'Last 1';
        con1.Email = 'test1@tester.com';
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Power Parking';
        con1.AccountId = acc.Id;
        INSERT con1;

        Contact con2 = new Contact();
        con2.FirstName = 'First 2';
        con2.LastName = 'Last 2';
        con2.Email = 'test2@tester.com';
        con2.Type_of_Tenant_Data__c = 'Parking';
        con2.Tenant_Name__c = 'BEX Parking';
        con2.AccountId = acc.Id;
        INSERT con2;

        Lead lead = new Lead();
        lead.FirstName = 'lead test';
        lead.LastName = 'ignore';
        lead.Email = 'lead@tester.com';
        lead.Type_of_Tenant_Data__c = 'Parking';
        lead.Tenant_Name__c = 'BEX Parking';
        lead.Company = 'Test Comp';
        INSERT lead;

        List<String> profileToShow = new List<String>{'System Administrator','OVG Entertainment'};

        CreateLeadForParkingController.getObjectRecordTypes('Lead','New_Monthly_Bex_Parking_Lead');
        CreateLeadForParkingController.getObjectRecordTypes('Lead','Add_Bex_Spaces_for_Existing_Monthly_Account');
        CreateLeadForParkingController.getContactTenantName(con1.Id);
        CreateLeadForParkingController.getContactTenantName(con2.Id);
        CreateLeadForParkingController.convertLead(con1.Id, acc.Id, lead.Id);
        CreateLeadForParkingController.getProfile();
        CreateLeadForParkingController.getVenues('OVG Entertainment',profileToShow);
        CreateLeadForParkingController.getParkingLocations('System Administrator',null);
    }
}
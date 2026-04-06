@isTest
public with sharing class CheckContactExistTestController {
    @isTest
    static void testContactExist(){
        Account account = new Account();
        account.Name = 'Power Parking Customer';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '12 Test 12';
        con1.email = 'test1@tester.com';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Power Parking';
        con1.Power_Parking__c = true;
        INSERT con1;

        Contact con2 = new Contact();
        con2.lastname = '13 Test 12';
        con2.Phone = '11111111';
        con2.accountId = account.Id;
        con2.Type_of_Tenant_Data__c = 'Parking';
        con2.Tenant_Name__c = 'Power Parking';
        con2.Power_Parking__c = true;
        INSERT con2;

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
        lead2.Status = 'New';
        lead2.LeadSource = 'Other';
        lead2.Type_of_Tenant_Data__c = 'Parking';
        lead2.Tenant_Name__c = 'Power Parking';
        INSERT lead2;

        CheckContactExistController.checkContactExist(lead1.Id);
        CheckContactExistController.checkContactExist(lead2.Id);
    }
}
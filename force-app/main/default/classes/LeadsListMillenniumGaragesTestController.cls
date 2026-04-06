@isTest
public with sharing class LeadsListMillenniumGaragesTestController {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Millennium Garages';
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
        lead.Form_Product__c = 'Test Form';
        lead.Type_of_Tenant_Data__c='Parking';
        lead.Tenant_Name__c = 'Millennium Garages';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
            LeadsListMillenniumGaragesController.countTotalLeadList('New','Test 1','Other','TODAY','Test Form','Test 1');
            LeadsListMillenniumGaragesController.countTotalLeadList('New','Test 1','Other','LAST_N_DAYS:7','Test Form','Test 1');
            LeadsListMillenniumGaragesController.countTotalLeadList('New','Test 1','Other','This_Month','all','Test 1');
            LeadsListMillenniumGaragesController.countTotalLeadList('New','Test 1','Other','Last_Month','all','Test 1');
            LeadsListMillenniumGaragesController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListMillenniumGaragesController.parkingLocationList();
            LeadsListMillenniumGaragesController.getObjectRecordTypes('Lead','New_Monthly_Parking_Lead_Millennium_Garages');
            LeadsListMillenniumGaragesController.getLeadList(0,'New','Test 1','Other','TODAY','all','Test 1');
            LeadsListMillenniumGaragesController.getLeadList(0,'New','Test 1','Other','LAST_N_DAYS:7','all','Test 1');
            LeadsListMillenniumGaragesController.getLeadList(0,'New','Test 1','Other','This_Month','Test Form','Test 1');
            LeadsListMillenniumGaragesController.getLeadList(0,'New','Test 1','Other','Last_Month','Test Form','Test 1');
            LeadsListMillenniumGaragesController.getFilterData('Lead', 'Millennium Garages');
        Test.stopTest();
    }
}
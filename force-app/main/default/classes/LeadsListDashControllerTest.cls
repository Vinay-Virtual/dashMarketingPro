@isTest
public with sharing class LeadsListDashControllerTest {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Dash';
        SI.Stage__c = 'Active Contract';
        SI.State__c = 'Test State';
        SI.Region__c = 'Test City';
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
        lead.Type_of_Tenant_Data__c='Parking';
        lead.Tenant_Name__c = 'Dash';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
            LeadsListDashController.countTotalLeadList('New','Other','Test State','Test City','Test 1','TODAY','Test 1');
            LeadsListDashController.countTotalLeadList('New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test 1');
            LeadsListDashController.countTotalLeadList('New','Other','Test State','Test City','Test 1','This_Month','Test 1');
            LeadsListDashController.countTotalLeadList('New','Other','Test State','Test City','Test 1','Last_Month','Test 1');
            LeadsListDashController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListDashController.parkingLocationList('all','all');
            LeadsListDashController.parkingLocationList('Test State','all');
            LeadsListDashController.parkingLocationList('all','Test City');
            LeadsListDashController.stateList();
            LeadsListDashController.cityList('all');
            LeadsListDashController.cityList('Test City');
            LeadsListDashController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','TODAY','Test 1');
            LeadsListDashController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test 1');
            LeadsListDashController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','This_Month','Test 1');
            LeadsListDashController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','Last_Month','Test 1');
        Test.stopTest();
    }
}
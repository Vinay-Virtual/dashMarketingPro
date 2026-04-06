@isTest
public with sharing class LeadsListRiversideControllerTest {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Riverside';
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
        lead.Type_of_Tenant_Data__c='Parking';
        lead.Tenant_Name__c = 'Riverside';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
            LeadsListRiversideController.countTotalLeadList('New','Test 1','Other','TODAY','Test 1');
            LeadsListRiversideController.countTotalLeadList('New','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListRiversideController.countTotalLeadList('New','Test 1','Other','This_Month','Test 1');
            LeadsListRiversideController.countTotalLeadList('New','Test 1','Other','Last_Month','Test 1');
            LeadsListRiversideController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListRiversideController.parkingLocationList();
            LeadsListRiversideController.getObjectRecordTypes('Lead','New_Monthly_Parking_Lead_Riverside');
            LeadsListRiversideController.getLeadList(0,'New','Test 1','Other','TODAY','Test 1');
            LeadsListRiversideController.getLeadList(0,'New','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListRiversideController.getLeadList(0,'New','Test 1','Other','This_Month','Test 1');
            LeadsListRiversideController.getLeadList(0,'New','Test 1','Other','Last_Month','Test 1');
            LeadsListRiversideController.getFilterData('Lead','Riverside');
        Test.stopTest();
    }
}
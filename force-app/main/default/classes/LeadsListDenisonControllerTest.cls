@isTest
public with sharing class LeadsListDenisonControllerTest {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Denison';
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
        lead.Tenant_Name__c = 'Denison';
        lead.Form_Product__c = 'Test Form';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
        	List<String> loc = new List<String>{'Northgate Station Lot 1','Northgate Station Lot 2'};
            LeadsListDenisonController.countTotalLeadList(loc,'New','Other','Test State','Test City','Test 1','TODAY','Test Form','Test 1');
            LeadsListDenisonController.countTotalLeadList(loc,'New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test Form','Test 1');
            LeadsListDenisonController.countTotalLeadList(loc,'New','Other','Test State','Test City','Test 1','This_Month','Test Form','Test 1');
            LeadsListDenisonController.countTotalLeadList(loc,'New','Other','Test State','Test City','Test 1','Last_Month','Test Form','Test 1');
            LeadsListDenisonController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListDenisonController.parkingLocationList('all','all',loc);
            LeadsListDenisonController.parkingLocationList('Test State','all',loc);
            LeadsListDenisonController.parkingLocationList('all','Test City',loc);
            LeadsListDenisonController.stateList(loc);
            LeadsListDenisonController.cityList('all',loc);
            LeadsListDenisonController.cityList('Test City',loc);
            LeadsListDenisonController.getLeadList(0, loc,'New','Other','Test State','Test City','Test 1','TODAY','Test Form','Test 1');
            LeadsListDenisonController.getLeadList(0,loc, 'New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test Form','Test 1');
            LeadsListDenisonController.getLeadList(0,loc, 'New','Other','Test State','Test City','Test 1','This_Month','Test Form','Test 1');
            LeadsListDenisonController.getLeadList(0,loc, 'New','Other','Test State','Test City','Test 1','Last_Month','Test Form','Test 1');
            LeadsListDenisonController.getFilterData('Lead','Denison');
        Test.stopTest();
    }
}
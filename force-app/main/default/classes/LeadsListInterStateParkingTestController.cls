@isTest
public class LeadsListInterStateParkingTestController {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Interstate Parking';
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
        lead.Tenant_Name__c = 'Interstate Parking';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
        LeadsListInterStateParkingController.countTotalLeadList('New','Other','Test State','Test City','Test 1','TODAY','Test 1');
        LeadsListInterStateParkingController.countTotalLeadList('New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test 1');
        LeadsListInterStateParkingController.countTotalLeadList('New','Other','Test State','Test City','Test 1','This_Month','Test 1');
        LeadsListInterStateParkingController.countTotalLeadList('New','Other','Test State','Test City','Test 1','Last_Month','Test 1');
        LeadsListInterStateParkingController.getLeadPicklistValues('Lead','LeadSource');
        LeadsListInterStateParkingController.parkingLocationList('all','all');
        LeadsListInterStateParkingController.parkingLocationList('Test State','all');
        LeadsListInterStateParkingController.parkingLocationList('all','Test City');
        LeadsListInterStateParkingController.stateList();
        LeadsListInterStateParkingController.cityList('all');
        LeadsListInterStateParkingController.cityList('Test City');
        LeadsListInterStateParkingController.getObjectRecordTypes('Site_Information__c','Interstate_Parking');
        LeadsListInterStateParkingController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','TODAY','Test 1');
        LeadsListInterStateParkingController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','LAST_N_DAYS:7','Test 1');
        LeadsListInterStateParkingController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','This_Month','Test 1');
        LeadsListInterStateParkingController.getLeadList(0, 'New','Other','Test State','Test City','Test 1','Last_Month','Test 1');
        LeadsListInterStateParkingController.getFilterData('Lead','Interstate Parking');
        Test.stopTest();
    }
}
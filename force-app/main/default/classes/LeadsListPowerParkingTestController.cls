@isTest
public class LeadsListPowerParkingTestController {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Tenant_Name__c = 'Power Parking';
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
        lead.Tenant_Name__c = 'Power Parking';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
        	LeadsListPowerParkingController.countTotalLeadList('New','Test 1','Other','TODAY','Test 1');
        	LeadsListPowerParkingController.countTotalLeadList('New','Test 1','Other','LAST_N_DAYS:7','Test 1');
        	LeadsListPowerParkingController.countTotalLeadList('New','Test 1','Other','This_Month','Test 1');
        	LeadsListPowerParkingController.countTotalLeadList('New','Test 1','Other','Last_Month','Test 1');
            LeadsListPowerParkingController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListPowerParkingController.parkingLocationList();
            LeadsListPowerParkingController.getLeadList(0,'New','Test 1','Other','TODAY','Test 1');
        	LeadsListPowerParkingController.getLeadList(0,'New','Test 1','Other','LAST_N_DAYS:7','Test 1');
        	LeadsListPowerParkingController.getLeadList(0,'New','Test 1','Other','This_Month','Test 1');
        	LeadsListPowerParkingController.getLeadList(0,'New','Test 1','Other','Last_Month','Test 1');
            LeadsListPowerParkingController.getFilterData('Lead','Power Parking');
        Test.stopTest();
    }
}
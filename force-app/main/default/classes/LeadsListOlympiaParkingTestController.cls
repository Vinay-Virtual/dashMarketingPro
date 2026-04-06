@isTest
public class LeadsListOlympiaParkingTestController {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Olympia Parking';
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
        lead.Tenant_Name__c = 'Olympia Parking';
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
            LeadsListOlympiaParkingController.countTotalLeadList('New','Test 1','Other','TODAY','Test 1');
            LeadsListOlympiaParkingController.countTotalLeadList('New','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListOlympiaParkingController.countTotalLeadList('New','Test 1','Other','This_Month','Test 1');
            LeadsListOlympiaParkingController.countTotalLeadList('New','Test 1','Other','Last_Month','Test 1');
            LeadsListOlympiaParkingController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListOlympiaParkingController.parkingLocationList();
            LeadsListOlympiaParkingController.getLeadList(0,'New','Test 1','Other','TODAY','Test 1');
            LeadsListOlympiaParkingController.getLeadList(0,'New','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListOlympiaParkingController.getLeadList(0,'New','Test 1','Other','This_Month','Test 1');
            LeadsListOlympiaParkingController.getLeadList(0,'New','Test 1','Other','Last_Month','Test 1');
            LeadsListOlympiaParkingController.getFilterData('Lead','Olympia Parking');
        Test.stopTest();
    }
}
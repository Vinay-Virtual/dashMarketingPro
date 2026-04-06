@isTest
public class LeadsListOVGEntertainmentTestController {
    static void setup() {
        Venue__c venue = new Venue__c();
        venue.Name = 'Test Venue';
        INSERT venue;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Venue__c = venue.Id;
        SI.Type_of_Tenant_Data__c = 'Venue';
        SI.Tenant_Name__c = 'OVG Entertainment';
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
        lead.Type_of_Tenant_Data__c = 'Venue';
        lead.Tenant_Name__c = 'OVG Entertainment';
        lead.Venue__c = venue.Id;
        lead.Venue_For_Sharing_Rules__c = venue.Name;
        INSERT lead;
    }
    @isTest
    static void leadListTest(){
        Test.startTest();
            LeadsListOVGEntertainmentController.countTotalLeadList('New','Test Venue','Test 1','Other','TODAY','Test 1');
            LeadsListOVGEntertainmentController.countTotalLeadList('New','Test Venue','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListOVGEntertainmentController.countTotalLeadList('New','Test Venue','Test 1','Other','This_Month','Test 1');
            LeadsListOVGEntertainmentController.countTotalLeadList('New','Test Venue','Test 1','Other','Last_Month','Test 1');
            LeadsListOVGEntertainmentController.getLeadPicklistValues('Lead','LeadSource');
            LeadsListOVGEntertainmentController.parkingLocationList('all');
            LeadsListOVGEntertainmentController.getLeadList(0,'New','Test Venue','Test 1','Other','TODAY','Test 1');
            LeadsListOVGEntertainmentController.getLeadList(0,'New','Test Venue','Test 1','Other','LAST_N_DAYS:7','Test 1');
            LeadsListOVGEntertainmentController.getLeadList(0,'New','Test Venue','Test 1','Other','This_Month','Test 1');
            LeadsListOVGEntertainmentController.getLeadList(0,'New','Test Venue','Test 1','Other','Last_Month','Test 1');
            LeadsListOVGEntertainmentController.getVenueList();
            LeadsListOVGEntertainmentController.getFilterData('Lead', 'OVG Entertainment');
        Test.stopTest();
    }
}
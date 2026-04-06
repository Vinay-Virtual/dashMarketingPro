@isTest
public class BDOppListPowerParkingTestController {
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c='Parking';
        SI.Tenant_Name__c = 'Power Parking';
        SI.Stage__c = 'Prospective Parking Location';
        SI.Region_Val__c = 'Raleigh';
        SI.Total_Bays__c = 100;
        INSERT SI;

        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Power Parking';
        con1.Power_Parking__c = true;
        INSERT con1;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.StageName='Pending';
        opp.CloseDate= System.today();
        opp.Parking_Location__c = SI.Id;
        opp.Contact__c = con1.Id;
        opp.AccountId = account.Id;
        opp.Type_of_Tenant_Data__c = 'Parking';
        opp.Tenant_Name__c = 'Power Parking';
        INSERT opp;
    }
    @isTest
    static void oppListTest(){
        Test.startTest();
        	BDOppListPowerParkingController.countTotalOppList('Pending','Test 1','Raleigh','Less than 50','','11 Test');
        	BDOppListPowerParkingController.countTotalOppList('Pending','Test 1','Raleigh','Less than 100','','11 Test');
            BDOppListPowerParkingController.countTotalOppList('Pending','Test 1','Raleigh','Less than 200','','11 Test');
            BDOppListPowerParkingController.countTotalOppList('Pending','Test 1','Raleigh','Less than 500','','11 Test');
            BDOppListPowerParkingController.countTotalOppList('Pending','Test 1','Raleigh','Greater than 500','','11 Test');
            BDOppListPowerParkingController.getPicklistValues('Opportunity','StageName');
            BDOppListPowerParkingController.parkingLocationList('Raleigh');
            BDOppListPowerParkingController.getOppList(0,'Pending','Test 1','Raleigh','Less than 50','','11 Test');
            BDOppListPowerParkingController.getOppList(0,'Pending','Test 1','Raleigh','Less than 100','','11 Test');
            BDOppListPowerParkingController.getOppList(0,'Pending','Test 1','Raleigh','Less than 200','','11 Test');
            BDOppListPowerParkingController.getOppList(0,'Pending','Test 1','Raleigh','Less than 500','','11 Test');
            BDOppListPowerParkingController.getOppList(0,'Pending','Test 1','Raleigh','Greater than 500','','11 Test');
        Test.stopTest();
    }
}
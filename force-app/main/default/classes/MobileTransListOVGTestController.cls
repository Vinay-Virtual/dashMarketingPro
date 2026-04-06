@isTest
public  class MobileTransListOVGTestController {
    static void setup() {
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='OVG Entertainment';
        account.Type_of_Tenant_Data__c='Venue';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Venue';
        con1.Tenant_Name__c = 'OVG Entertainment';
        con1.OVG__c = true;
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;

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

        Mobile_Transaction2__c mobTrans = new Mobile_Transaction2__c();
        mobTrans.Contact__c = con1.Id;
        mobTrans.Name = '1234';
        mobTrans.Parking_Location__c = SI.Id;
        mobTrans.Event_Name__c = 'Test Event';
        mobTrans.Transaction_Date__c = System.today();
        mobTrans.Paid_Amount__c = 12;
        mobTrans.Type_of_Tenant_Data__c = 'Venue';
        mobTrans.Tenant_Name__c = 'OVG Entertainment';
        mobTrans.Source__c = 'ParkWhiz';
        INSERT mobTrans;
    }
    @isTest
    static void mobTransListTest(){
        Test.startTest();
        Datetime todayDate = Date.today();
        String todayDateString = todayDate.format('yyyy-MM-dd');
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','ParkWhiz','TODAY','',true);
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','all','LAST_N_DAYS:7','',true);
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','all','This_Month','',true);
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','all','Last_Month','',true);
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','ParkWhiz','all',todayDateString,true);
        MobileTransListOVGController.countTotalTransList('Test Venue','Test 1','Test Event','ParkWhiz','TODAY','',false);

        MobileTransListOVGController.parkingLocationList('all');
        MobileTransListOVGController.getVenueList();
        
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','ParkWhiz','TODAY','',true);
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','all','LAST_N_DAYS:7','',true);
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','all','This_Month','',true);
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','ParkWhiz','Last_Month','',true);
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','all','all',todayDateString,true);
        MobileTransListOVGController.getMobTransList(0,'Test Venue','Test 1','Test Event','ParkWhiz','TODAY','',false);
        MobileTransListOVGController.getFilterData('Transaction','OVG Entertainment');
        Test.stopTest();
    }

}
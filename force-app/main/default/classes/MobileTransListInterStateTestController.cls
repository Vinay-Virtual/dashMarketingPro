@isTest
public  class MobileTransListInterStateTestController {
    static void setup() {
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='Interstate Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Interstate Parking';
        con1.Interstate_Parking__c = true;
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Tenant_Name__c = 'Interstate Parking';
        SI.Stage__c = 'Active Contract';
        SI.Region_Val__c = 'Test City';
        INSERT SI;

        Mobile_Transaction2__c mobTrans = new Mobile_Transaction2__c();
        mobTrans.Contact__c = con1.Id;
        mobTrans.Name = '1234';
        mobTrans.Parking_Location__c = SI.Id;
        mobTrans.Event_Name__c = 'Test Event';
        mobTrans.Transaction_Date__c = System.today();
        mobTrans.Paid_Amount__c = 12;
        INSERT mobTrans;
    }
    @isTest
    static void mobTransListTest(){
        Test.startTest();
        Datetime todayDate = Date.today();
        String todayDateString = todayDate.format('yyyy-MM-dd');
        MobileTransListInterStateController.countTotalTransList('Test 1','Test Event','TODAY','','Single Use','all','Test 1',true);
        MobileTransListInterStateController.countTotalTransList('Test 1','Test Event','LAST_N_DAYS:7','','','all','Test 1',true);
        MobileTransListInterStateController.countTotalTransList('Test 1','Test Event','This_Month','','','all','Test 1',true);
        MobileTransListInterStateController.countTotalTransList('Test 1','Test Event','Last_Month','','','all','Test 1',true);
        MobileTransListInterStateController.countTotalTransList('Test 1','Test Event','all',todayDateString,'','all','Test 1',true);

        MobileTransListInterStateController.parkingLocationList();
        MobileTransListInterStateController.getObjectRecordTypes('Lead','Interstate_Parking');
        
        MobileTransListInterStateController.getMobTransList(0,'Test 1','Test Event','TODAY','','Single Use','all','Test 1',true);
        MobileTransListInterStateController.getMobTransList(0,'Test 1','Test Event','LAST_N_DAYS:7','','','all','Test 1',true);
        MobileTransListInterStateController.getMobTransList(0,'Test 1','Test Event','This_Month','','','all','Test 1',true);
        MobileTransListInterStateController.getMobTransList(0,'Test 1','Test Event','Last_Month','','','all','Test 1',true);
        MobileTransListInterStateController.getMobTransList(0,'Test 1','Test Event','all',todayDateString,'','all','Test 1',true);
        MobileTransListInterStateController.getFilterData('Transaction','Interstate Parking');
        Test.stopTest();
    }

}
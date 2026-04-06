@isTest
public with sharing class MobileTransPark1ChicagoControllerTest {
    static void setup() {
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='Park1 Chicago';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Park1 Chicago';
        con1.Olympia_Parking__c = true;
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Tenant_Name__c = 'Park1 Chicago';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Stage__c = 'Active Contract';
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
        MobileTransListPark1ChicagoController.countTotalTransList('Test 1','Test Event','TODAY','','all',true);
        MobileTransListPark1ChicagoController.countTotalTransList('Test 1','Test Event','LAST_N_DAYS:7','','all',true);
        MobileTransListPark1ChicagoController.countTotalTransList('Test 1','Test Event','This_Month','','all',true);
        MobileTransListPark1ChicagoController.countTotalTransList('Test 1','Test Event','Last_Month','','all',true);
        MobileTransListPark1ChicagoController.countTotalTransList('Test 1','Test Event','all',todayDateString,'all',true);

        MobileTransListPark1ChicagoController.parkingLocationList();
        
        MobileTransListPark1ChicagoController.getMobTransList(0,'Test 1','Test Event','TODAY','','all',true);
        MobileTransListPark1ChicagoController.getMobTransList(0,'Test 1','Test Event','LAST_N_DAYS:7','','all',true);
        MobileTransListPark1ChicagoController.getMobTransList(0,'Test 1','Test Event','This_Month','','all',true);
        MobileTransListPark1ChicagoController.getMobTransList(0,'Test 1','Test Event','Last_Month','','all',true);
        MobileTransListPark1ChicagoController.getMobTransList(0,'Test 1','Test Event','all',todayDateString,'all',true);
        MobileTransListPark1ChicagoController.getFilterData('Transaction','PARK1 Chicago');
        Test.stopTest();
    }

}
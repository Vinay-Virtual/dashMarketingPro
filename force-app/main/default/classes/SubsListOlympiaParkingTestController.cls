@isTest
public  class SubsListOlympiaParkingTestController {
    @testSetup
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 12';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Olympia Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Account account = new Account();
        account.Name = 'Test12 Parking Customer';
        account.Tenant_Name__c='Olympia Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '12 Test 12';
        con1.email = 'con12@test.com';
        con1.ParkIt_Id__c = '12';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Olympia Parking';
        INSERT con1;
	
        Parkit_Monthly_Subscription__c pms = new Parkit_Monthly_Subscription__c();
        pms.Contact__c = con1.Id;
        pms.Parking_Location__c = SI.Id;
        pms.Status__c = 'Active';
        pms.Tenant_Type__c = 'Parking';
        pms.Tenant_Name__c = 'Olympia Parking';
        pms.Start_Date__c = System.today();
        pms.End_Date__c = System.today();
        pms.Payment_Method__c = 'Check';
        INSERT pms;

        Parkit_Monthly_Subscription__c pms1 = new Parkit_Monthly_Subscription__c();
        pms1.Contact__c = con1.Id;
        pms1.Parking_Location__c = SI.Id;
        pms1.Status__c = 'Active';
        pms1.Tenant_Type__c = 'Parking';
        pms1.Tenant_Name__c = 'Olympia Parking';
        pms1.Start_Date__c = System.today() - 1;
        pms1.End_Date__c = System.today();
        pms1.Payment_Method__c = 'Check';
        INSERT pms1;

    }
	@isTest
    static void subsListTest(){
        Test.startTest();
        SubscriptionListOlympiaParkingController.countTotalContactList('Test 12','Active','12 Test 12','TODAY','TODAY');
        SubscriptionListOlympiaParkingController.countTotalContactList('Test 12','Active','12 Test 12','YESTERDAY','YESTERDAY');
        SubscriptionListOlympiaParkingController.countTotalContactList('all','all',null,'LAST_N_DAYS:7','LAST_N_DAYS:7');
        SubscriptionListOlympiaParkingController.countTotalContactList('all','all',null,'This_Month','This_Month');
        SubscriptionListOlympiaParkingController.parkingLocationList();
        SubscriptionListOlympiaParkingController.getPicklistValues('Parkit_Monthly_Subscription__c','Status__c');
        SubscriptionListOlympiaParkingController.getSubscriptionList(0,'all','all',null,'TODAY','TODAY');
        SubscriptionListOlympiaParkingController.getSubscriptionList(0,'all','all',null,'YESTERDAY','YESTERDAY');
        SubscriptionListOlympiaParkingController.getSubscriptionList(0,'Test 12','Active','12 Test 12','LAST_N_DAYS:7','LAST_N_DAYS:7');
        SubscriptionListOlympiaParkingController.getSubscriptionList(0,'Test 12','Active','12 Test 12','This_Month','This_Month');
        Test.stopTest();
    }
}
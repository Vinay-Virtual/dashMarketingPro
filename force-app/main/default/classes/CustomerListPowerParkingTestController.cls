@isTest
public  class CustomerListPowerParkingTestController {
    @testSetup
    static void setup() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Power Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Product2 product = new Product2();
        product.Name = 'Pro 1';
        product.IsActive = true;
        INSERT product;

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
        //con1.Total_Mobile_Transactions__c = 2;
        INSERT con1;
	
        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 1.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;
        
        CHRGFYNG__Chargify_subscription__c ccs = new CHRGFYNG__Chargify_subscription__c();
        ccs.CHRGFYNG__Contact__c = con1.Id;
        ccs.Name = 'Test Sub';
        ccs.Parking_Location__c = SI.Id;
        ccs.CHRGFYNG__State__c = 'active';
        ccs.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs.CHRGFYNG__Chargify_id__c = '1234';
        ccs.Type_of_Tenant_Data__c = 'Parking';
        ccs.Tenant_Name__c = 'Power Parking';
        INSERT ccs;

        CHRGFYNG__Chargify_subscription_components__c cs = new CHRGFYNG__Chargify_subscription_components__c();
        cs.CHRGFYNG__Product__c = product.Id;
        cs.CHRGFYNG__Chargify_subscription__c = ccs.Id;
        cs.CHRGFYNG__Chargify_id__c = '123';
        INSERT cs;

        //AccountWrapper wrapper = new AccountWrapper(ccs);

    }
	@isTest
    static void customerListTest(){
        Test.startTest();
        CustomerListPowerParkingController.parkingLocationList();
        CustomerListPowerParkingController.productsList();
        CustomerListPowerParkingController.getContactList(0,'all','all','all','11 Test');
        CustomerListPowerParkingController.getContactList(0,'active','Test 1','Pro 1','11 Test');
        CustomerListPowerParkingController.countTotalContactList('active','all','Pro 1','11 Test');
        CustomerListPowerParkingController.countTotalContactList('active','Test 1','Pro 1','11 Test');
        Test.stopTest();
    }
}
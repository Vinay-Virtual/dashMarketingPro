@isTest
private class ContactFieldsControllerTest {
    @isTest
    private static void testContactFieldsController(){
        Account account = new Account();
        account.Name = 'Customers';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Contact contacts = new Contact();
        contacts.Email =  'App22@test.com';
        contacts.Tenant_Name__c = 'Power Parking';
        contacts.Type_of_Tenant_Data__c = 'Parking';
        contacts.Lastname='App 26';
        contacts.AccountId=account.Id;
        contacts.Sex__c = 'Male';
        contacts.Phone = '787872';
        contacts.Age_10_yr__c = '30-40';
        contacts.Zip_Code__c = '21212';
        INSERT contacts;

        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Power Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Mobile_Transaction2__c mobTrans = new Mobile_Transaction2__c();
        mobTrans.Contact__c = contacts.Id;
        mobTrans.Name = '1234';
        mobTrans.Parking_Location__c = SI.Id;
        mobTrans.Event_Name__c = 'Test Event';
        mobTrans.Transaction_Date__c = System.today();
        mobTrans.Paid_Amount__c = 12;
        mobTrans.Type_of_Tenant_Data__c = 'Parking';
        mobTrans.Tenant_Name__c = 'Power Parking';
        INSERT mobTrans;

        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 1.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;

        CHRGFYNG__Chargify_subscription__c ccs1 = new CHRGFYNG__Chargify_subscription__c();
        ccs1.CHRGFYNG__Contact__c = contacts.Id;
        ccs1.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs1.CHRGFYNG__Chargify_id__c = '1234';
        ccs1.Type_of_Tenant_Data__c = 'Parking';
        ccs1.Tenant_Name__c = 'Select Garages';
        INSERT ccs1;

        CHRGFYNG__Chargify_transaction__c ct = new CHRGFYNG__Chargify_transaction__c();
        ct.CHRGFYNG__Chargify_subscription__c = ccs1.Id;
        ct.CHRGFYNG__Contact__c = contacts.Id;  
        ct.CHRGFYNG__Amount__c = 12;
        ct.CHRGFYNG__Success__c = true;
        ct.CHRGFYNG__Transaction_created_at__c = System.today();
        ct.Parking_Location__c = SI.Id;
        ct.CHRGFYNG__Chargify_site__c = csc.Id;
        ct.CHRGFYNG__Chargify_id__c = '223';
        INSERT ct;

        Test.startTest();
        ContactFieldsController.getTransactionData(contacts.Id);
        Test.stopTest();
    }
 }
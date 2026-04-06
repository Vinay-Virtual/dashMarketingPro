@isTest
public class UpdateContactGaragesCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Select Garages Customers';
        account.Tenant_Name__c='Select Garages';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 11';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Select Garages';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts = new Contact();
        contacts.Email =  'App22@test.com';
        contacts.Tenant_Name__c = 'Select Garages';
        contacts.Type_of_Tenant_Data__c = 'Parking';
        contacts.Lastname='App 26';
        contacts.AccountId=account.Id;
        contacts.Select_Garages__c = false;
        INSERT contacts;
        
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

        CHRGFYNG__Chargify_subscription__c ccs2 = new CHRGFYNG__Chargify_subscription__c();
        ccs2.CHRGFYNG__Contact__c = contacts.Id;
        ccs2.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs2.CHRGFYNG__Chargify_id__c = '234';
        ccs2.Type_of_Tenant_Data__c = 'Parking';
        ccs2.Tenant_Name__c = 'Select Garages';
        INSERT ccs2;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
            UpdateContactGaragesCheckBoxBatch be = new UpdateContactGaragesCheckBoxBatch();
		    database.executeBatch(be);
        Test.stopTest();
    }
}
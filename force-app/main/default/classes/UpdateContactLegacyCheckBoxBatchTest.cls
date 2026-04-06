@isTest
public class UpdateContactLegacyCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account1 = new Account();
        account1.Name = 'Legacy1 Customers';
        account1.Tenant_Name__c='Legacy Parking';
        account1.Type_of_Tenant_Data__c='Parking';
        INSERT account1;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 7 Jun';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Legacy Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  '7Jun@test.com';
        contacts1.Tenant_Name__c = 'Legacy Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Leg 261';
        contacts1.AccountId=account1.Id;
        contacts1.Legacy_Parking__c = false;
        INSERT contacts1;
        
        CHRGFYNG__Chargify_site_config__c csc = new CHRGFYNG__Chargify_site_config__c();
        csc.Name = 'Test 1.garage.chargify.com';
        csc.CHRGFYNG__API_Key__c = '12345678';
        INSERT csc;

        CHRGFYNG__Chargify_subscription__c ccs1 = new CHRGFYNG__Chargify_subscription__c();
        ccs1.CHRGFYNG__Contact__c = contacts1.Id;
        ccs1.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs1.CHRGFYNG__Chargify_id__c = '1234';
        ccs1.Type_of_Tenant_Data__c = 'Parking';
        ccs1.Tenant_Name__c = 'Legacy Parking';
        INSERT ccs1;

        CHRGFYNG__Chargify_subscription__c ccs2 = new CHRGFYNG__Chargify_subscription__c();
        ccs2.CHRGFYNG__Contact__c = contacts1.Id;
        ccs2.CHRGFYNG__Chargify_site__c = csc.Id;
        ccs2.CHRGFYNG__Chargify_id__c = '234';
        ccs2.Type_of_Tenant_Data__c = 'Parking';
        ccs2.Tenant_Name__c = 'Legacy Parking';
        INSERT ccs2;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
            UpdateContactLegacyCheckBoxBatch be = new UpdateContactLegacyCheckBoxBatch();
		    database.executeBatch(be);
        Test.stopTest();
    }
}
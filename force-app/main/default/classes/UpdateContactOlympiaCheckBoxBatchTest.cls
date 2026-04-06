@isTest
public class UpdateContactOlympiaCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Olympia Customers';
        account.Tenant_Name__c='Olympia Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'o1@test.com';
        contacts1.Tenant_Name__c = 'Olympia Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Ol 1';
        contacts1.AccountId=account.Id;
        contacts1.Olympia_Parking__c = false;
        INSERT contacts1;
        
        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        
        mobTrans.add(new Mobile_Transaction2__c(Name='124',Account_Parker__c=account.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Olympia Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;

        Parkit_Monthly_Subscription__c pms1 = new Parkit_Monthly_Subscription__c();
        pms1.Contact__c = contacts1.Id;
        pms1.Tenant_Name__c = 'Olympia Parking';
        pms1.Tenant_Type__c = 'Parking';
        pms1.Payment_Method__c = 'Card Auto';
        pms1.Status__c = 'Active';
        pms1.Parking_Location__c = pl.Id;
        INSERT pms1;

    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        UpdateContactOlympiaCheckBoxBatch be = new UpdateContactOlympiaCheckBoxBatch();
		database.executeBatch(be);
    }
}
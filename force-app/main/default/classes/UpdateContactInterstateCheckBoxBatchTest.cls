@isTest
public class UpdateContactInterstateCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Interstate Customers';
        account.Tenant_Name__c='Interstate Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Interstate Parking';
        pl.Stage__c = 'Active Contract';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'I1@test.com';
        contacts1.Tenant_Name__c = 'Interstate Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='I 1';
        contacts1.AccountId=account.Id;
        contacts1.Interstate_Parking__c = false;
        INSERT contacts1;
        
        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        
        mobTrans.add(new Mobile_Transaction2__c(Name='45',Account_Parker__c=account.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='Interstate Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        UpdateContactInterstateCheckBoxBatch be = new UpdateContactInterstateCheckBoxBatch();
		database.executeBatch(be);
    }
}
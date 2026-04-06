@isTest
public class UpdateContactBexCheckBoxBatchTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'BEX Customers';
        account.Tenant_Name__c='BEX Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Stage__c = 'Active Contract';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Bex Parking';
        INSERT pl;

        Contact contacts1 = new Contact();
        contacts1.Email =  'b1@test.com';
        contacts1.Tenant_Name__c = 'BEX Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='b 1';
        contacts1.AccountId=account.Id;
        contacts1.Bex_Parking__c = false;
        INSERT contacts1;
        
        Parking_Monthly_Subscription__c pms = new 	Parking_Monthly_Subscription__c();
        pms.Contact__c = contacts1.Id;
        pms.Parking_Location__c = pl.Id;
        pms.Start_Date__c = System.today();
        pms.Tenant_Type__c = 'Parking';
        pms.Tenant_Name__c = 'Bex Parking';
        pms.Status__c =  'Active';
        INSERT pms;

        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        
        mobTrans.add(new Mobile_Transaction2__c(Name='1121',Account_Parker__c=account.Id, Contact__c=contacts1.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='BEX Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;
    }

    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        UpdateContactBexCheckBoxBatch be = new UpdateContactBexCheckBoxBatch();
		database.executeBatch(be);
    }
}
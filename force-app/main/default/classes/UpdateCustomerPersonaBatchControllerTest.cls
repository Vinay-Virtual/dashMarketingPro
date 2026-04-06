@isTest
public class UpdateCustomerPersonaBatchControllerTest {
    @testSetup
    static void setup(){
        Account account = new Account();
        account.Name = 'Mob Parking Customers';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Contact contacts1 = new Contact();
        contacts1.Email =  'mob1@test.com';
        contacts1.Tenant_Name__c = 'Power Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Mob 1';
        contacts1.AccountId=account.Id;
        contacts1.Commuter__c = true;
        contacts1.Morning_Parker__c = true;
        contacts1.Midday_Parker__c = true;
        contacts1.Evening_Parker__c = true;
        contacts1.Weekend_Morning__c = true;
        contacts1.Weekend_Evening__c = true;
        //contacts1.Persona__c = null;
        INSERT contacts1;
    }
    @isTest
    static void updateContactCheckBox(){
        Test.startTest();
        UpdateCustomerPersonaBatchController be = new UpdateCustomerPersonaBatchController();
		database.executeBatch(be);
        Test.stopTest();
    }
}
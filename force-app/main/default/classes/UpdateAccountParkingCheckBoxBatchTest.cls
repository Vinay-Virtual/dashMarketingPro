@isTest
public  class UpdateAccountParkingCheckBoxBatchTest {
    @testSetup
    static void setup() {
        // Account account1 = new Account();
        // account1.Name = 'Power Customers';
        // account1.Tenant_Name__c='Power Parking';
        // account1.Type_of_Tenant_Data__c='Parking';
        // account1.Power_Parking__c = false;
        // INSERT account1;

        Account account2 = new Account();
        account2.Name = 'Olympia Customers';
        account2.Tenant_Name__c='Olympia Parking';
        account2.Type_of_Tenant_Data__c='Parking';
        account2.Olympia_Parking__c = false;
        INSERT account2;

        // Account account3 = new Account();
        // account3.Name = 'Bex Customers';
        // account3.Tenant_Name__c='Bex Parking';
        // account3.Type_of_Tenant_Data__c='Parking';
        // account3.BEX_Parking__c = false;
        // INSERT account3;

        // Account account4 = new Account();
        // account4.Name = 'Interstate Customers';
        // account4.Tenant_Name__c='Interstate Parking';
        // account4.Type_of_Tenant_Data__c='Parking';
        // account4.Interstate_Parking__c = false;
        // INSERT account4;

        // Contact contacts1 = new Contact();
        // contacts1.Email =  'power@test.com';
        // contacts1.Tenant_Name__c = 'Power Parking';
        // contacts1.Type_of_Tenant_Data__c = 'Parking';
        // contacts1.Lastname='Test 1';
        // contacts1.AccountId=account1.Id;
        // contacts1.Power_Parking__c = true;
        // INSERT contacts1;

        Contact contacts2 = new Contact();
        contacts2.Email =  'olympia@test.com';
        contacts2.Tenant_Name__c = 'Olympia Parking';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='Test 2';
        contacts2.AccountId=account2.Id;
        contacts2.Olympia_Parking__c = true;
        INSERT contacts2;

        // Contact contacts3 = new Contact();
        // contacts3.Email =  'bex@test.com';
        // contacts3.Tenant_Name__c = 'Bex Parking';
        // contacts3.Type_of_Tenant_Data__c = 'Parking';
        // contacts3.Lastname='Test 3';
        // contacts3.AccountId=account3.Id;
        // contacts3.BEX_Parking__c = true;
        // INSERT contacts3;

        // Contact contacts4 = new Contact();
        // contacts4.Email =  'interstate@test.com';
        // contacts4.Tenant_Name__c = 'Interstate Parking';
        // contacts4.Type_of_Tenant_Data__c = 'Parking';
        // contacts4.Lastname='Test 4';
        // contacts4.AccountId=account4.Id;
        // contacts4.Interstate_Parking__c = true;
        // INSERT contacts4;
    }

    @isTest
    static void updateAccountCheckBox(){
        Test.startTest();
            UpdateAccountParkingCheckBoxBatch be = new UpdateAccountParkingCheckBoxBatch();
            database.executeBatch(be);
            Test.stopTest();
    }
}
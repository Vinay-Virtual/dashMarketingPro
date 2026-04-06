@isTest
public  class UpdateAccountBexCheckBoxTestBatch {
    @testSetup
    static void setup() {
        Account account3 = new Account();
        account3.Name = 'Bex Customers';
        account3.Tenant_Name__c='Bex Parking';
        account3.Type_of_Tenant_Data__c='Parking';
        account3.BEX_Parking__c = false;
        INSERT account3;

        Contact contacts3 = new Contact();
        contacts3.Email =  'bex@test.com';
        contacts3.Tenant_Name__c = 'Bex Parking';
        contacts3.Type_of_Tenant_Data__c = 'Parking';
        contacts3.Lastname='Test 3';
        contacts3.AccountId=account3.Id;
        contacts3.BEX_Parking__c = true;
        INSERT contacts3;

    }

    @isTest
    static void updateAccountCheckBox(){
        Test.startTest();
            UpdateAccountBexCheckBoxBatch be = new UpdateAccountBexCheckBoxBatch();
            database.executeBatch(be);
            Test.stopTest();
    }
}
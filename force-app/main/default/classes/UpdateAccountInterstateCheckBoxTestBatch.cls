@isTest
public  class UpdateAccountInterstateCheckBoxTestBatch {
    @testSetup
    static void setup() {
        Account account4 = new Account();
        account4.Name = 'Interstate Customers';
        account4.Tenant_Name__c='Interstate Parking';
        account4.Type_of_Tenant_Data__c='Parking';
        account4.Interstate_Parking__c = false;
        INSERT account4;

        Contact contacts4 = new Contact();
        contacts4.Email =  'interstate@test.com';
        contacts4.Tenant_Name__c = 'Interstate Parking';
        contacts4.Type_of_Tenant_Data__c = 'Parking';
        contacts4.Lastname='Test 4';
        contacts4.AccountId=account4.Id;
        contacts4.Interstate_Parking__c = true;
        INSERT contacts4;
    }

    @isTest
    static void updateAccountCheckBox(){
        Test.startTest();
            UpdateAccountInterstateCheckBoxBatch be = new UpdateAccountInterstateCheckBoxBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
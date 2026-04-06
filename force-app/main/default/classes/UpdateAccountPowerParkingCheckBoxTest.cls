@isTest
public  class UpdateAccountPowerParkingCheckBoxTest {
    @testSetup
    static void setup() {
        Account account1 = new Account();
        account1.Name = 'Power Customers';
        account1.Tenant_Name__c='Power Parking';
        account1.Type_of_Tenant_Data__c='Parking';
        account1.Power_Parking__c = false;
        INSERT account1;

        Contact contacts1 = new Contact();
        contacts1.Email =  'power@test.com';
        contacts1.Tenant_Name__c = 'Power Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='Test 1';
        contacts1.AccountId=account1.Id;
        contacts1.Power_Parking__c = true;
        INSERT contacts1;

    }

    @isTest
    static void updateAccountCheckBox(){
        Test.startTest();
            UpdateAccountPowerParkingCheckBoxBatch be = new UpdateAccountPowerParkingCheckBoxBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
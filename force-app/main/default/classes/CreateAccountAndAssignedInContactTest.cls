@isTest
public class CreateAccountAndAssignedInContactTest {
    
    @testSetup
    static void setupData() {
        // Existing Account
        Account acc = new Account(Name = 'ExistingContact');
        insert acc;

        // Contact with matching name -> should link to existing Account
        Contact c1 = new Contact(LastName = 'ExistingContact', Type_of_Tenant_Data__c = 'Parking', Tenant_Name__c = 'Olympia Parking', Olympia_Parking__c = true, BEX_Parking__c = true, OVG__c = true, Interstate_Parking__c = true, Legacy_Parking__c = true, Select_Garages__c = true, Park1_Chicago__c = true, ParkX__c = true, Riverside__c = true, Denison__c = true, Millennium_Garages__c = true, Nationwide_Parking__c = true, One_Parking__c = true, Driva_Parking__c = true);
        
        // Contact with new name -> should create new Account
        Contact c2 = new Contact(LastName = 'NewContact', Type_of_Tenant_Data__c = 'Parking', Tenant_Name__c = 'Olympia Parking', Olympia_Parking__c = true);
        
        // Contact already linked to Account -> should remain unchanged
        Contact c3 = new Contact(LastName = 'AlreadyLinked', AccountId = acc.Id, Type_of_Tenant_Data__c = 'Parking', Tenant_Name__c = 'Olympia Parking', Olympia_Parking__c = true);
        
        insert new List<Contact>{ c1, c2, c3 };
    }
    
    @isTest
    static void testBatchCreatesAndAssignsAccounts() {
        // Run the batch
        Test.startTest();
        Database.executeBatch(new CreateAccountAndAssignedInContactBatch(), 200);
        Test.stopTest();
        
        // Fetch updated contacts
        List<Contact> contacts = [
            SELECT Id, LastName, AccountId, Account.Name
            FROM Contact
            WHERE LastName IN ('ExistingContact', 'NewContact', 'AlreadyLinked')
        ];
        
        // Assertions
        for (Contact c : contacts) {
            if (c.LastName == 'ExistingContact') {
                System.assertEquals('ExistingContact', c.Account.Name, 'Should be linked to existing Account');
            }
            if (c.LastName == 'NewContact') {
                System.assertEquals('NewContact', c.Account.Name, 'Should create and link new Account');
            }
            if (c.LastName == 'AlreadyLinked') {
                System.assertEquals('ExistingContact', c.Account.Name, 'Should stay linked to existing Account');
            }
        }
    }
}

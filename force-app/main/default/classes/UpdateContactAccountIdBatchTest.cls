@isTest
public class UpdateContactAccountIdBatchTest {
    @testSetup
    static void setup() {
        Account partnerAccounts = new Account();
        partnerAccounts.Name = 'Olympia Parking User';
        partnerAccounts.Tenant_Name__c='Olympia Parking';
        partnerAccounts.Type_of_Tenant_Data__c='Parking';
        INSERT partnerAccounts;
        
        List<Account> accounts = new List<Account>();
        List<Contact> contacts = new List<Contact>();
        // insert 10 accounts
        for (Integer i=0;i<10;i++) {
            accounts.add(new Account(Name='Account '+i,
                Tenant_Name__c='Olympia Parking', Type_of_Tenant_Data__c='Parking'));
        }
        insert accounts;
        // find the account just inserted. add contact for each
        for (Account account : [select id, Name from account WHERE Tenant_Name__c='Olympia Parking']) {
            contacts.add(new Contact(
                lastname=account.Name, accountId=account.id,Type_of_Tenant_Data__c = 'Parking',
                 Tenant_Name__c = 'Olympia Parking'));
        }
        insert contacts;
    }
    
	@isTest
    static void updateAccTest(){
        Test.startTest();
        UpdateContactAccountIdBatch be = new UpdateContactAccountIdBatch();
		database.executeBatch(be);
        Test.stopTest();
        
        Contact con = [Select Account.Name from Contact where Tenant_Name__c = 'Olympia Parking' LIMIT 1];
        system.assertEquals('Olympia Parking User', con.Account.Name);
        
        //System.assertEquals(10, [select count() from Account where Tenant_Name__c = 'Olympia Parking']);

        //Contact contData = [select Account.Name from Contact where id=:contacts[0].id];
        //system.assertEquals('Olympia Parking User', contData.Account.Name);
    }
}
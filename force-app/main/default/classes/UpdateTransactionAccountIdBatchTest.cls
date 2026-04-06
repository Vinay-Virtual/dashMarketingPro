@isTest
public class UpdateTransactionAccountIdBatchTest {
    @testSetup
    static void setup() {
        Account partnerAccounts = new Account();
        partnerAccounts.Name = 'Olympia Parking User';
        partnerAccounts.Tenant_Name__c='Olympia Parking';
        partnerAccounts.Type_of_Tenant_Data__c='Parking';
        INSERT partnerAccounts;
        
        Site_Information__c si = new Site_Information__c();
        si.Name = 'Test Parking';
        si.Alt_ParkIt_Name__c = 'Test Parking';
        si.Tenant_Name__c = 'Olympia Parking';
        si.Type_of_Tenant_Data__c = 'Parking';
        si.Stage__c = 'Active Contract';
        INSERT si;

        List<Account> accounts = new List<Account>();
        List<Contact> contacts = new List<Contact>();
        List<Mobile_Transaction2__c> transactions = new List<Mobile_Transaction2__c>();
        // insert 10 accounts
        for (Integer i=0;i<10;i++) {
            accounts.add(new Account(Name='Account '+i,
                Tenant_Name__c='Olympia Parking', Type_of_Tenant_Data__c='Parking'));
        }
        insert accounts;
        

        for (Account account : [select id, Name from account WHERE Tenant_Name__c='Olympia Parking']) {
            contacts.add(new Contact(
                lastname=account.Name, accountId=account.id,Type_of_Tenant_Data__c = 'Parking',
                 Tenant_Name__c = 'Olympia Parking'));
        }
        insert contacts;
        // find the account just inserted. add contact for each
        for (Contact cont : [select id, AccountId from Contact WHERE Tenant_Name__c='Olympia Parking']) {
            transactions.add(new Mobile_Transaction2__c(
                Account_Parker__c=cont.AccountId,Contact__c=cont.Id,Type_of_Tenant_Data__c = 'Parking',
                 Tenant_Name__c = 'Olympia Parking',Parking_Location__c=si.Id));
        }
        insert transactions;
    }
    
	@isTest
    static void updateAccTest(){
        Test.startTest();
        UpdateTransactionAccountIdBatch be = new UpdateTransactionAccountIdBatch();
		database.executeBatch(be);
        Test.stopTest();
        
        Mobile_Transaction2__c tr = [Select Account_Parker__r.Name from Mobile_Transaction2__c where Tenant_Name__c = 'Olympia Parking' LIMIT 1];
        system.assertEquals('Olympia Parking User', tr.Account_Parker__r.Name);

    }
}
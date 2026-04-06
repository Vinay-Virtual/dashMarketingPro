@isTest
public class UpdateOpportunityAccountIdBatchTest {
    @testSetup
    static void setup() {
        Account partnerAccounts = new Account();
        partnerAccounts.Name = 'Olympia Parking User';
        partnerAccounts.Tenant_Name__c='Olympia Parking';
        partnerAccounts.Type_of_Tenant_Data__c='Parking';
        INSERT partnerAccounts;
        
        List<Account> accounts = new List<Account>();
        List<Opportunity> opps = new List<Opportunity>();
        // insert 10 accounts
        for (Integer i=0;i<10;i++) {
            accounts.add(new Account(Name='Account '+i,
                Tenant_Name__c='Olympia Parking', Type_of_Tenant_Data__c='Parking'));
        }
        insert accounts;
        date mydate = date.parse('11/16/2023');
        
        // find the account just inserted. add contact for each
        for (Account account : [select id, Name from account WHERE Tenant_Name__c='Olympia Parking']) {
            opps.add(new Opportunity(Name=account.Name,
                AccountId=account.Id, Type_of_Tenant_Data__c = 'Parking',
                 Tenant_Name__c = 'Olympia Parking',Monthly_Subscription_Status__c = '',
                StageName='Pending',CloseDate=mydate));
        }
        insert opps;
    }
    
	@isTest
    static void updateAccTest(){
        Test.startTest();
        UpdateOpportunityAccountIdBatch be = new UpdateOpportunityAccountIdBatch();
		database.executeBatch(be);
        Test.stopTest();
        
        //Opportunity opp = [Select Account.Name from Opportunity where Tenant_Name__c = 'Olympia Parking' LIMIT 1];
        //system.assertEquals('Olympia Parking User', opp.Account.Name);
    }
}
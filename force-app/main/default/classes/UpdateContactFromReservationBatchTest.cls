@isTest
public class UpdateContactFromReservationBatchTest {
    @testSetup
    static void setup() {
        Account partnerAccounts = new Account();
        partnerAccounts.Name = 'Zocalo';
        partnerAccounts.Tenant_Name__c='Zocalo';
        partnerAccounts.Type_of_Tenant_Data__c='Food Truck';
        INSERT partnerAccounts;
        
        List<Contact> contacts = new List<Contact>();
        for (Integer i=0;i<10;i++) {
            contacts.add(new Contact(
                lastname='Test '+i, accountId=partnerAccounts.Id,Type_of_Tenant_Data__c = 'Food Truck',
                 Tenant_Name__c = 'Zocalo',Total_Spend_On_Transactions__c = 1,
                Total_Transactions__c= 1));
        }
        insert contacts;
        date mydate = date.parse('11/16/2023');
        List<Reservation__c> reser = new List<Reservation__c>();
        for (Contact contact : [select id, Name from Contact WHERE Tenant_Name__c='Zocalo']) {
            reser.add(new Reservation__c(
                Contact__c=contact.Id, Amount_Paid__c = 23,Type_of_Tenant_Data__c = 'Food Truck',
                 Tenant_Name__c = 'Zocalo', Date__c=mydate,Party_Size__c=2));
        }
        insert reser;
    }
    
	@isTest
    static void check(){
        Test.startTest();
        UpdateContactFromReservationBatch be = new UpdateContactFromReservationBatch();
		database.executeBatch(be);
        Test.stopTest();
        
        Reservation__c res = [Select Contact__r.Account.Name from Reservation__c where Tenant_Name__c = 'Zocalo' LIMIT 1];
        system.assertEquals('Zocalo', res.Contact__r.Account.Name);    
    }
}
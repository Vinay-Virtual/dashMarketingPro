@isTest
public class dontSynToTrueForLastTransBatchTest {
    @testSetup
    static void setup(){
        Account acc = new Account();
        acc.Name = 'Acc1';
        acc.Tenant_Name__c='Legacy Parking';
        acc.Type_of_Tenant_Data__c='Parking';
        acc.Legacy_Parking__c = true;
        INSERT acc;

        Contact con = new Contact();
        con.LastName = 'Test';
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Tenant_Name__c = 'Legacy Parking';
        con.AccountId = acc.Id;
        con.OVG__c = true;
        con.Dont_Sync_to_MC__c = false;
        INSERT con;
        
        Site_Information__c loc = new Site_Information__c();
        loc.Name = 'Test Venue';
        loc.Tenant_Name__c = 'Legacy Parking';
        loc.Type_of_Tenant_Data__c = 'Parking';
        INSERT loc;

        Mobile_Transaction2__c ma = new Mobile_Transaction2__c();
        ma.Type_of_Tenant_Data__c = 'Parking';
        ma.Tenant_Name__c = 'Legacy Parking';
        ma.Contact__c = con.Id;
        ma.Parking_Location__c = loc.Id;
        INSERT ma;
        
        System.Test.setCreatedDate(ma.Id, System.now().addMonths(-7)); // 7 Months ago
    }

    @isTest
    static void updateContact(){
        Test.startTest();
            dontSynToTrueForLastTransBatch be = new dontSynToTrueForLastTransBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
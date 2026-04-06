@isTest
public class dontSynToTrueForOVGBatchTest {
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
        INSERT con;
        
        Site_Information__c loc = new Site_Information__c();
        loc.Name = 'Test Venue';
        loc.Tenant_Name__c = 'OVG Entertainment';
        loc.Type_of_Tenant_Data__c = 'Venue';
        INSERT loc;

        Venue__c vn = new Venue__c();
        vn.Name = 'Venue 1';
        vn.Tenant_Name__c = 'OVG Entertainment';
        Insert vn;

        Mobile_Transaction2__c ma = new Mobile_Transaction2__c();
        ma.Type_of_Tenant_Data__c = 'Venue';
        ma.Tenant_Name__c = 'OVG Entertainment';
        ma.Contact__c = con.Id;
        ma.Parking_Location__c = loc.Id;
        ma.Venue__c = vn.Id;
        Insert ma;
    }

    @isTest
    static void updateContact(){
        Test.startTest();
            dontSynToTrueForOVGBatch be = new dontSynToTrueForOVGBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
@isTest
public class dontSynToTrueForInterstateBatchTest {
    @testSetup
    static void setup(){
        Account acc = new Account();
        acc.Name = 'Acc1';
        acc.Tenant_Name__c='Interstate Parking';
        acc.Type_of_Tenant_Data__c='Parking';
        acc.Legacy_Parking__c = true;
        INSERT acc;

        Contact con = new Contact();
        con.LastName = 'Test';
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Tenant_Name__c = 'Interstate Parking';
        con.AccountId = acc.Id;
        con.Interstate_Parking__c = true;
        INSERT con;
    }

    @isTest
    static void updateContact(){
        Test.startTest();
            dontSynToTrueForInterstateBatch be = new dontSynToTrueForInterstateBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
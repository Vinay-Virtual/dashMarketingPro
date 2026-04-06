@isTest
public class dontSynToTrueForSelectGaragesBatchTest {
    @testSetup
    static void setup(){
        Account acc = new Account();
        acc.Name = 'Acc1';
        acc.Tenant_Name__c='Select Garages';
        acc.Type_of_Tenant_Data__c='Parking';
        acc.Select_Garages__c = true;
        INSERT acc;

        Contact con = new Contact();
        con.LastName = 'Test';
        con.Type_of_Tenant_Data__c = 'Parking';
        con.Tenant_Name__c = 'Select Garages';
        con.AccountId = acc.Id;
        con.Select_Garages__c = true;
        INSERT con;
    }

    @isTest
    static void updateContact(){
        Test.startTest();
            dontSynToTrueForSelectGaragesBatch be = new dontSynToTrueForSelectGaragesBatch();
            database.executeBatch(be);
        Test.stopTest();
    }
}
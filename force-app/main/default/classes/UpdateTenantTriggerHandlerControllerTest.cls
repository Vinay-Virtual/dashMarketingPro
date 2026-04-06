@isTest
public with sharing class UpdateTenantTriggerHandlerControllerTest {
    @testSetup
    static void setup(){
       Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test 1';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Tenant_Name__c = 'Bex Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        et4ae5__Automated_Send__c trigSend = new et4ae5__Automated_Send__c();
        trigSend.et4ae5__FromName__c = 'BEX Parking';
        trigSend.et4ae5__EmailName__c = 'ThankYou_Mobile Transaction';
        trigSend.et4ae5__FromEmail__c = 'test@tester.com';
        trigSend.Name = 'Test Name';
        //trigSend.Tenant_Name__c = 'BEX Parking';
        INSERT trigSend;

        et4ae5__IndividualEmailResult__c emailResult = new et4ae5__IndividualEmailResult__c();
        emailResult.Parking_Location__c = SI.Id;
        //emailResult.Tenant_Name__c = 'BEX Parking';
        emailResult.et4ae5__FromName__c = 'BEX Parking';
        emailResult.et4ae5__SubjectLine__c = '10% OFF - Thank You For Parking with Us!!';
        emailResult.et4ae5__TriggeredSendDefinition__c = trigSend.Id;
        INSERT emailResult;
    }

    @isTest
    static void testBatchExecution() {
        List<et4ae5__Automated_Send__c> triggerSend = [SELECT Id, et4ae5__FromName__c, Tenant_Name__c FROM et4ae5__Automated_Send__c WHERE et4ae5__FromName__c = 'BEX Parking'];
        List<et4ae5__IndividualEmailResult__c> emailResults = [SELECT Id, et4ae5__FromName__c, Tenant_Name__c FROM et4ae5__IndividualEmailResult__c WHERE et4ae5__FromName__c = 'BEX Parking'];
        Test.startTest();
            UpdateTenantTriggerHandlerController.updateTenantTriggerSend(triggerSend);
            UpdateTenantTriggerHandlerController.updateTenantIndivialResult(emailResults);
        Test.stopTest();
    }
}
@isTest
public class ListSendEmailTestController {
	@isTest
    static void emailTest(){
        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='Power Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Power Parking';
        con1.Power_Parking__c = true;
        INSERT con1;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.StageName='Pending';
        opp.CloseDate= System.today();
        opp.Contact__c = con1.Id;
        opp.AccountId = account.Id;
        opp.Type_of_Tenant_Data__c = 'Parking';
        opp.Tenant_Name__c = 'Power Parking';
        INSERT opp;

        Lead lead = new Lead();
        lead.Email = 'leadtest@tester.com';
        lead.LastName = 'Test';
        lead.Company = 'Test Com';
        INSERT lead;
        
        String templatesFolder = 'PowerParkingEmailTemplates';
        EmailTemplate et = [SELECT Id, Name, Subject, HtmlValue, EnhancedLetterheadId, EnhancedLetterhead.LetterheadHeader, EnhancedLetterhead.LetterheadFooter FROM EmailTemplate WHERE Folder.DeveloperName =: templatesFolder LIMIT 1];
        
        String emailAddress = 'support@mypowerparking.com';

        List<String> contactIds = new List<String>();
        contactIds.add(con1.Id);
        List<String> leadIds = new List<String>();
        leadIds.add(lead.Id);
        List<String> oppIds = new List<String>();
        oppIds.add(opp.Id);
        ListSendEmailController.fetchEmailTemplates(templatesFolder);ListSendEmailController.fetchEmails(templatesFolder);
        ListSendEmailController.sendTemplateEmail(et.Id, contactIds,emailAddress,'CustomerList');
        ListSendEmailController.sendTemplateEmail(et.Id, leadIds,emailAddress,'LeadList');
        ListSendEmailController.sendTemplateEmail(et.Id, oppIds,emailAddress,'opportunityList');
        ListSendEmailController.sendCustomEmail(contactIds, 'Subject Test', 'Subject Body',emailAddress,'CustomerList');
        ListSendEmailController.sendCustomEmail(leadIds, 'Subject Test', 'Subject Body',emailAddress,'LeadList');
        ListSendEmailController.sendCustomEmail(oppIds, 'Subject Test', 'Subject Body',emailAddress,'opportunityList');
    }
}
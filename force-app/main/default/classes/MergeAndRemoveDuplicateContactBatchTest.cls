@isTest
public class MergeAndRemoveDuplicateContactBatchTest {
    @testSetup
    static void setup(){
        
        Account account = new Account();
        account.Name = 'BEX Customers';
        account.Tenant_Name__c='BEX Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account;

        Site_Information__c pl = new Site_Information__c();
        pl.Name = 'Location 1';
        pl.Stage__c = 'Active Contract';
        pl.Type_of_Tenant_Data__c = 'Parking';
        pl.Tenant_Name__c = 'Bex Parking';
        INSERT pl;

        List<Contact> conList = new List<Contact>();

        Contact contacts1 = new Contact();
        contacts1.Email =  'b1@test.com';
        contacts1.Tenant_Name__c = 'BEX Parking';
        contacts1.Type_of_Tenant_Data__c = 'Parking';
        contacts1.Lastname='b 1';
        contacts1.AccountId=account.Id;
        contacts1.Bex_Parking__c = false;
        conList.add(contacts1);
        //INSERT contacts1;

        Contact contacts2 = new Contact();
        contacts2.Email =  'b1@test.com';
        contacts2.Tenant_Name__c = 'BEX Parking';
        contacts2.Type_of_Tenant_Data__c = 'Parking';
        contacts2.Lastname='c 1';
        contacts2.AccountId=account.Id;
        contacts2.Bex_Parking__c = false;
        contacts2.Phone = '1234567890';
        conList.add(contacts2);
        //INSERT contacts2;
        INSERT conList;
        
        Lead lead = new Lead();
        lead.Email = 'b1@test.com';
        lead.FirstName = 'Test 1';
        lead.LastName = 'Last';
        lead.Company = 'Test Com';
        lead.Parking_Location__c = pl.Id;
        lead.LeadSource = '';
        lead.Status = 'New';
        lead.LeadSource = 'Other';
        lead.Type_of_Tenant_Data__c = 'Parking';
        lead.Tenant_Name__c = 'Bex Parking';
        INSERT lead;

        Contact con1 = [SELECT Id FROM Contact WHERE Lastname='b 1' LIMIT 1];

        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(lead.Id);
        lc.setAccountId(account.Id);
        lc.setDoNotCreateOpportunity(true);
        lc.setContactId(con1.Id);
        lc.setConvertedStatus('Qualified');
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        Database.LeadConvertResult lcr = Database.convertLead(lc);

        Contact con = [SELECT Id FROM Contact WHERE Lastname='c 1' LIMIT 1];

        RecordType mrt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Bex_Parking' AND  SobjectType = 'Parking_Monthly_Subscription__c' LIMIT 1];

        List<Parking_Monthly_Subscription__c> pms = new List<Parking_Monthly_Subscription__c>();
        pms.add(new Parking_Monthly_Subscription__c(RecordTypeId = mrt.Id,Contact__c = con.Id,Parking_Location__c = pl.Id,Start_Date__c = System.today(),Tenant_Type__c = 'Parking',Tenant_Name__c = 'BEX Parking',Status__c =  'Active'));
        INSERT pms;

        List<Mobile_Transaction2__c> mobTrans = new List<Mobile_Transaction2__c>();
        mobTrans.add(new Mobile_Transaction2__c(Name='1121',Account_Parker__c=account.Id, Contact__c=con.Id,Type_of_Tenant_Data__c='Parking',Tenant_Name__c='BEX Parking',Parking_Location__c=pl.Id));
        INSERT mobTrans;

        /*List<QRForm__c> qrForm = new List<QRForm__c>();
        qrForm.add(new QRForm__c(Name='1121',Contact__c=con.Id,Type_of_Tenant_Data__c= 'Parking',Tenant_Name__c='BEX Parking',Parking_Location__c=pl.Id,What_brings_you_here_today_text__c='I\'m not sure yet'));
        INSERT qrForm;*/

        List<et4ae5__Automated_Send__c> trigSend = new List<et4ae5__Automated_Send__c>();
        trigSend.add(new et4ae5__Automated_Send__c(et4ae5__FromName__c = 'BEX Parking',et4ae5__EmailName__c = 'ThankYou_Mobile Transaction',et4ae5__FromEmail__c = 'test@tester.com',Name = 'Test Name',Tenant_Name__c = 'BEX Parking'));
        INSERT trigSend;
                
        List<et4ae5__IndividualEmailResult__c> emailResult = new List<et4ae5__IndividualEmailResult__c>();
        emailResult.add(new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c=con.Id,Parking_Location__c = pl.Id,et4ae5__FromName__c = 'BEX Parking',et4ae5__SubjectLine__c = '10% OFF - Thank You For Parking with Us!!',et4ae5__TriggeredSendDefinition__c = trigSend[0].Id));        
        INSERT emailResult;

        List<Form__c> forms = new List<Form__c>();
        forms.add(new Form__c(Contact__c = con.Id, Name='Test Form', Tenant_Name__c = 'BEX Parking', Email__c = 'form@tester.com'));
        INSERT forms;


    }

    @isTest
    static void mergeDuplicateContacts(){
        Test.startTest();
            String jobId = System.schedule('MergeAndRemoveDuplicateContactSchedule: at 6 AM', '0 0 6 * * ?', new MergeAndRemoveDuplicateContactSchedule()); //AT 6 AM daily
            System.assertNotEquals(null, jobId);
            List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, CronJobDetail.Name, NextFireTime FROM CronTrigger WHERE Id = :jobId];
            // Assert that the job is scheduled as expected
            System.assertEquals(1, cronTriggers.size());
        Test.stopTest();
    }
}
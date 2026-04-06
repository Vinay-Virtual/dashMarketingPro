public class ListSendEmailController {
    @AuraEnabled(cacheable=true)
    public static List<EmailTemplate> fetchEmailTemplates(String templatesFolder) {
        system.debug('templatesFolder==>'+templatesFolder);
        return [SELECT Id, Name, Subject, HtmlValue, EnhancedLetterheadId, EnhancedLetterhead.LetterheadHeader, EnhancedLetterhead.LetterheadFooter FROM EmailTemplate WHERE Folder.DeveloperName =: templatesFolder];
    }
    @AuraEnabled
    public static List<String> fetchEmails(String templatesFolder) {
        List<String> emailLists = new List<String>();
        String loggedInUserEmail = UserInfo.getUserEmail();
        emailLists.add(loggedInUserEmail);
        if(templatesFolder == 'PowerParkingEmailTemplates'){
            List<String> addresses = new List<String>{'support@mypowerparking.com','monthlyparking@mypowerparking.com'};
            List<OrgWideEmailAddress> orgAddr = [SELECT Id, DisplayName, Address FROM OrgWideEmailAddress WHERE Address IN: addresses];
            if(orgAddr.size()>0){
                for(OrgWideEmailAddress org: orgAddr){
                    emailLists.add(org.Address);
                }
            }
        }
        return emailLists;
    }
    @AuraEnabled
    public static Map<String, String> sendTemplateEmail(String templateId, List<String> contactIds, String fromAddress, String listType){ 
        Map<String, String> resultMap = new Map<String, String>();
        system.debug(templateId+'=='+contactIds+'=='+fromAddress+'=='+listType);
        EmailTemplate emailTemplate = [SELECT Id,Subject,Body,HtmlValue From EmailTemplate where id =:templateId];
        List<OrgWideEmailAddress> orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: fromAddress];
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
        if(listType == 'CustomerList'){
            List<Contact> contacts = [SELECT Id, Email FROM Contact WHERE Id IN: contactIds];
            for (Contact contact : contacts) {
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(contact.Id);
                message.setSaveAsActivity(true); 
                message.setTemplateID(emailTemplate.Id);
                if(orgWideEmailAddress.size()>0){
                    message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                } else {
                    message.setSenderDisplayName('From: Dash Marketing');
                }
                message.toAddresses =  new String[] {contact.Email};
                messages.add(message);
            }
        }
        else if(listType == 'LeadList') {
            List<Lead> leads = [SELECT Id, Email FROM Lead WHERE Id IN: contactIds];
            for (Lead lead : leads) {
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(lead.Id);
                message.setSaveAsActivity(true); 
                message.setTemplateID(emailTemplate.Id);
                if(orgWideEmailAddress.size()>0){
                    message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                } else {
                    message.setSenderDisplayName('From: Dash Marketing');
                }
                message.toAddresses =  new String[] {lead.Email};
                messages.add(message);
            }
        }
        else if(listType == 'opportunityList') {
            List<Opportunity> opportunities = [SELECT Id, OwnerId, Contact__c, Contact__r.Email FROM Opportunity WHERE Id IN: contactIds];
            for (Opportunity opp : opportunities) {
                if(opp.Contact__r.Email != null){
                    Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                    message.setTargetObjectId(opp.Contact__c);
                    message.setSaveAsActivity(true); 
                    message.setTemplateID(emailTemplate.Id);
                    message.setWhatId(opp.Id);
                    if(orgWideEmailAddress.size()>0){
                        message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                    } else {
                        message.setSenderDisplayName('From: Dash Marketing');
                    }
                    message.toAddresses =  new String[] {opp.Contact__r.Email};
                    messages.add(message);
                }      
            }
        }
        List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(messages);
        for (Messaging.SendEmailResult result : sendResults) {
            if (result.isSuccess()) {
                // Email was sent successfully
                System.debug('Email sent successfully.');
                resultMap.put('Status','Success');
            } else {
                resultMap.put('Status','Error');
                // Handle the error
                for (Messaging.SendEmailError error : result.getErrors()) {
                    System.debug('Error sending email: ' + error.getMessage());
                    // You can log the error, display a message to the user, or take other appropriate action
                }
            }
        }
        return resultMap;
    }

    @AuraEnabled
    public static Map<String, String> sendCustomEmail(List<String> contactIds, String subject, String body, String fromAddress, String listType){
        system.debug('body==>');
        system.debug(body);
        Map<String, String> resultMap = new Map<String, String>();
        List<OrgWideEmailAddress> orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: fromAddress];
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
        if(listType == 'CustomerList'){
            List<Contact> contacts = [SELECT Id, Email FROM Contact WHERE Id IN: contactIds]; 
            for (Contact contact : contacts) {
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(contact.Id);
                message.setSaveAsActivity(true);
                message.setSubject(subject);
                message.setHtmlBody(body);
                message.toAddresses =  new String[] {contact.Email};
                if(orgWideEmailAddress.size()>0){
                    message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                } else {
                    message.setSenderDisplayName('From: Dash Marketing');
                }
                messages.add(message);
            }
        }
		else if(listType == 'LeadList') {
            List<Lead> leads = [SELECT Id, Email FROM Lead WHERE Id IN: contactIds];
            for (Lead lead : leads) {
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(lead.Id);
                message.setSaveAsActivity(true);
                message.setSubject(subject);
                message.setHtmlBody(body);
                message.toAddresses =  new String[] {lead.Email};
                if(orgWideEmailAddress.size()>0){
                    message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                } else {
                    message.setSenderDisplayName('From: Dash Marketing');
                }
                messages.add(message);
            }
        }
        else if(listType == 'opportunityList') {
            List<Opportunity> opportunities = [SELECT Id, OwnerId, Contact__c, Contact__r.Email FROM Opportunity WHERE Id IN: contactIds];
            for (Opportunity opp : opportunities) {
                if(opp.Contact__r.Email != null){
                    Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                    message.setTargetObjectId(opp.Contact__c);
                    message.setSaveAsActivity(true); 
                    message.setSubject(subject);
                    message.setHtmlBody(body);
                    message.setWhatId(opp.Id);
                    if(orgWideEmailAddress.size()>0){
                        message.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
                    } else {
                        message.setSenderDisplayName('From: Dash Marketing');
                    }
                    message.toAddresses =  new String[] {opp.Contact__r.Email};
                    messages.add(message);
                }      
            }
        }
        List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(messages);
        for (Messaging.SendEmailResult result : sendResults) {
            if (result.isSuccess()) {
                resultMap.put('Status','Success');
                System.debug('Email sent successfully.');
            } else {
                resultMap.put('Status','Error');
                // Handle the error
                for (Messaging.SendEmailError error : result.getErrors()) {
                    System.debug('Error sending email: ' + error.getMessage());
                    // You can log the error, display a message to the user, or take other appropriate action
                }
            }
        }
        resultMap.put('Status','Success');
        return resultMap;
    }
}
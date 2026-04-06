public with sharing class NewSiteInsuranceAttachmentsController {
    @InvocableMethod
    public static void sendInsuranceNotification(List<Id> recordId) {
        // Get the ContentDocumentId of the uploaded file (assuming only one file)
        List<Site_Information__c> location = [SELECT Id, Name, Budget__c, Contract__c, Estimated_Annual_Revenue__c, Address__c, Region_Val__c, State__c, Zip_Code__c,Type2__c FROM Site_Information__c Where Id =: recordId];

        String contractId = '';
        String locName = '';
        String locAddress = '';
        Decimal estimatedRevenue = 0;
        String operationType = '';
        if(location.size() > 0) {
            for(Site_Information__c loc:location){
                contractId = loc.Contract__c;
                locName = loc.Name;   
                locAddress = loc.Address__c + ', ' + loc.Region_Val__c + ', ' + loc.State__c + ', ' + loc.Zip_Code__c;   
                estimatedRevenue = loc.Estimated_Annual_Revenue__c != null ? loc.Estimated_Annual_Revenue__c : 0;
                operationType = loc.Type2__c;
            }
        }
        
        List<OrgWideEmailAddress> orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'Admin Dash Marketing'];

        List<ContentVersion> contentVersions = [SELECT Id, Title, VersionData, ContentDocumentId 
                                                FROM ContentVersion 
                                                WHERE Id = :contractId LIMIT 1];

        if (contentVersions.size() > 0) {
            // Prepare the email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            if(orgWideEmailAddress.size()>0){
                email.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
            } else {
                email.setSenderDisplayName('From: Dash Marketing');
            }
            email.setSubject('New Power Parking Site Contract Details');
            email.setToAddresses(new String[] { 'bstarr@acrisure.com','wyatt@mypowerparking.com','kasandra@dashmarketingroup.com' });
            String body = '<p>Hello Ben,</p><p>Please find the attached file below.</p>';
            body += '<p><b>Site Name</b>: ' +locName+ '</p>';
            body += '<p><b>Site Address</b>: ' +locAddress+ '</p>';
            body += '<p><b>Estimated Revenue</b>: ' +estimatedRevenue+ '</p>';
            body += '<p><b>Operation Type</b>: ' +operationType+ '</p>';
            email.setHtmlBody(body);

            // Attach the file
            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName(contentVersions[0].Title);
            attachment.setBody(contentVersions[0].VersionData);
            email.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });

            // Send the email
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        }
    }
}
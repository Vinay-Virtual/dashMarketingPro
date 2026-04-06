public with sharing class ContractBudgetAttachmentsController {
    @InvocableMethod
    public static void sendContactBudgetNotification(List<Id> recordId) {
        // Get the ContentDocumentId of the uploaded file (assuming only one file)
        List<Site_Information__c> location = [SELECT Id, Name, Budget__c, Contract__c, Address__c, Region_Val__c, State__c, Zip_Code__c, Contract_Type__c, Asset_Company_Owner__c, Operating_Date__c, Contract_End_Date__c, Termination_Rights__c, Permitting__c, New_Staff__c, Insurance__c, Estimated_Annual_Revenue__c, Expenses_Reimbursed__c FROM Site_Information__c Where Id =: recordId];

        List<String> conversionId = new List<String>();
        String locId = '';
        String locName = '';
        String locAddress = '';
        String contractType = '';
        String assetCompanyOwner = '';
        String operatingDate;
        String contractEndDate;
        String terminationRights = '';
        String permitting = '';
        String newStaff = '';
        String insurance = '';
        Decimal estimatedRevenue = 0;
        String expensesReimbursed = '';
        if(location.size() > 0) {
            for(Site_Information__c loc:location){
                conversionId.add(loc.Budget__c);
                conversionId.add(loc.Contract__c);
                locId = loc.Id;
                locName = loc.Name;   
                locAddress = loc.Address__c + ', ' + loc.Region_Val__c + ', ' + loc.State__c + ', ' + loc.Zip_Code__c;  
                contractType = loc.Contract_Type__c;
                assetCompanyOwner = loc.Asset_Company_Owner__c;
                operatingDate = loc.Operating_Date__c !=null ? date.valueOf(loc.Operating_Date__c).format() : '';
                contractEndDate = loc.Contract_End_Date__c !=null ? date.valueOf(loc.Contract_End_Date__c).format() : '';
                terminationRights = loc.Termination_Rights__c;
                permitting = loc.Permitting__c;
                newStaff = loc.New_Staff__c;
                insurance = loc.Insurance__c != null ? 'Yes' : 'No';
                estimatedRevenue = loc.Estimated_Annual_Revenue__c != null ? loc.Estimated_Annual_Revenue__c : 0;
                expensesReimbursed = loc.Expenses_Reimbursed__c != null ? loc.Expenses_Reimbursed__c : '';
            }
        }
        system.debug('contractEndDate==>'+contractEndDate);
        List<OrgWideEmailAddress> orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'Admin Dash Marketing'];

        List<ContentVersion> contentVersions = [SELECT Id, Title, VersionData, ContentDocumentId 
                                                FROM ContentVersion 
                                                WHERE Id IN: conversionId];

        if(contentVersions.size() > 0) {
            List<Messaging.EmailFileAttachment> email_attachments = new List<Messaging.EmailFileAttachment>();
            for(ContentVersion con:contentVersions){
                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.setFileName(con.Title);
                attachment.setBody(con.VersionData);
                email_attachments.add(attachment);
            }
            system.debug('email_attachments==>'+email_attachments);
            
            // Prepare the email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            if(orgWideEmailAddress.size()>0){
                email.setOrgWideEmailAddressId(orgWideEmailAddress[0].Id);
            } else {
                email.setSenderDisplayName('From: Dash Marketing');
            }
            email.setSubject('Contract & Budget for '+ locName);
            email.setToAddresses(new String[] { 'jbenson@mypowerparking.com','kasandra@dashmarketingroup.com' });
            String body = '<p>Hello Joe,</p><p>Please find the attached file below.</p>';
            body += '<p><b>Site Name</b>: ' +locName+ '</p>';
            body += '<p><b>Site Address</b>: ' +locAddress+ '</p>';
            body += '<p><b>Contract Type</b>: ' +contractType+ '</p>';
            body += '<p><b>Asset Company Owner</b>: ' +assetCompanyOwner+ '</p>';
            body += '<p><b>Operating Date</b>: ' +operatingDate+ '</p>';
            body += '<p><b>Contract End Date</b>: ' +contractEndDate+ '</p>';
            body += '<p><b>Termination Rights</b>: ' +terminationRights+ '</p>';
            body += '<p><b>Permitting</b>: ' +permitting+ '</p>';
            body += '<p><b>New Staff</b>: ' +newStaff+ '</p>';
            body += '<p><b>Insurance</b>: ' +insurance+ '</p>';
            body += '<p><b>Estimated Revenue</b>: ' +estimatedRevenue+ '</p>';
            body += '<p><b>Expenses Reimbursed</b>: ' +expensesReimbursed+ '</p>';
            String url = 'https://dashmarketingllc.lightning.force.com/lightning/r/Site_Information__c/'+locId;
            body += '<p><b>* If you have a Dash account, <a href="'+url+'">click here</a> to login and view the locations full details</b></p>';
            email.setHtmlBody(body);
            email.setFileAttachments(email_attachments);

            // Send the email
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        }
    }
}
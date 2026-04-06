public with sharing class CreateParkingLocationController {
    @AuraEnabled
    public static String getObjectRecordTypes(String objectApiName, String devName) {
        List<RecordType> recType =  [SELECT Id FROM RecordType WHERE SObjectType = :objectApiName AND DeveloperName =: devName];
        String recId = '';
        if(recType.size()>0){
            recId = recType[0].Id;
        }
        return recId;
    }

    @AuraEnabled
    public static string uploadFiles(String fileName, String fileType, String base64Data) {
        // Convert base64 string to Blob
        Blob fileBody = EncodingUtil.base64Decode(base64Data);
        String contentId = '';
        // Create ContentVersion record (stores file version info)
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = fileName;
        contentVersion.PathOnClient = fileName;
        contentVersion.VersionData = fileBody;
        INSERT contentVersion;
        
        contentId = contentVersion.Id;
        system.debug('contentVersion====>'+contentId);
        return contentVersion.Id;
    }

    /** Link Uploaded doc of Power Parking with the particular users of Public Group  */
    @AuraEnabled
    public static void linkUploadedContent(String recordId, List<String> contentVersionIds){
        system.debug('uploadList==>'+recordId);
        //Map<String, Object> priceEntries_data_array = (Map<String, Object>) JSON.deserializeUntyped(base64Data);
        system.debug(contentVersionIds);
        List<Group> groups = [SELECT Id FROM Group WHERE DeveloperName = 'Power_Parking_Document_Access'];
        if(groups.size()>0){
            //system.debug('groups==>'+groups[0].Id);
            Id loggedInUserId = UserInfo.getUserId();
            List<Id> usersId = new List<Id>();
            List<GroupMember> groupMembers = [SELECT UserOrGroupId FROM GroupMember WHERE GroupId =: groups[0].Id];
            system.debug('groupMembers==>'+groupMembers);
            for(GroupMember gMember: groupMembers){
                //No need to add owner id if already in Public Group 
                if(gMember.UserOrGroupId != loggedInUserId){
                    usersId.add(gMember.UserOrGroupId);   
               }
            }
            List<ContentVersion> contentVersionList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds];
            system.debug('contentVersionList==>'+contentVersionList);
            List<ContentDocumentLink> contentDocLink = new List<ContentDocumentLink>();
            for(ContentVersion conVer : contentVersionList){
                system.debug('ContentDocumentId==>'+conVer.ContentDocumentId);
                for(Integer i=0;i<usersId.size();i++){
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.ContentDocumentId = conVer.ContentDocumentId;
                    cdl.ShareType = 'V';  // Viewer permission
                    cdl.LinkedEntityId = usersId[i];
                    contentDocLink.add(cdl);   
                }
            }
            system.debug('contentDocLink==>'+contentDocLink);
            if(contentDocLink.size()>0){
                INSERT contentDocLink;
            }
        }
    }

    /** To Get Existing Power Parking location for edit form  */
    @AuraEnabled
    public static List<parkLocWrapper> getLocation(String locationId){
        /*List<ContentDocumentLink> conDocLink = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: locationId];
        system.debug('conDocLink==>'+conDocLink);
        Set<String> conDocIds = new Set<String>();
        for(ContentDocumentLink docLink: conDocLink){
            conDocIds.add(docLink.ContentDocumentId);
        }
        system.debug(conDocIds);*/

        Set<String> publishedIds = new Set<String>();
        List<Site_Information__c> getPublishedIds = [SELECT Id, Budget__c, Contract__c, Pl_Documents__c, Existing_Monthlies__c FROM Site_Information__c WHERE Id =: locationId LIMIT 1 ];
        system.debug('getPublishedIds==>'+getPublishedIds);
        for(Site_Information__c siteInfo: getPublishedIds){
            if(siteInfo.Budget__c != ''){
                publishedIds.add(siteInfo.Budget__c);
            }
            if(siteInfo.Contract__c != ''){
                publishedIds.add(siteInfo.Contract__c);
            }
            if(siteInfo.Pl_Documents__c != ''){
                publishedIds.add(siteInfo.Pl_Documents__c);
            }
            if(siteInfo.Existing_Monthlies__c != ''){
                publishedIds.add(siteInfo.Existing_Monthlies__c);
            }
        }

        List<ContentDocument> contentDocument = [SELECT Id, LatestPublishedVersionId, Title FROM ContentDocument WHERE LatestPublishedVersionId IN: publishedIds];
        system.debug('contentDocument==>'+contentDocument);
        Map<String, String> contentData = new Map<String, String>();
        for(ContentDocument conDoc: contentDocument){
            contentData.put(conDoc.LatestPublishedVersionId ,conDoc.Title);
        }
        system.debug('contentData==>'+contentData);

        List<parkLocWrapper> siteInfoWrapper = new List<parkLocWrapper>();
        List<Site_Information__c> siteInfoList = [SELECT Id, Transient_Platform__c, Transient_System_Used__c, Enforced__c ,Flex_Pass__c, Validations__c, Monthlies__c, Budget__c, Contract__c, Pl_Documents__c, Migration_of_exisiting_monthlies__c,Existing_Monthlies__c, Insurance__c,Total_Transient__c  FROM Site_Information__c WHERE Id =: locationId LIMIT 1 ];
        system.debug('siteInfoList==>'+siteInfoList);
        for(Site_Information__c siteInfo: siteInfoList){
            parkLocWrapper oWrapper = new parkLocWrapper();
            oWrapper.transientPlatform = siteInfo.Transient_Platform__c;
            oWrapper.transientSystemUsed = siteInfo.Transient_System_Used__c != null ? siteInfo.Transient_System_Used__c : '';
            oWrapper.Enforced = siteInfo.Enforced__c;
            oWrapper.flexPass = siteInfo.Flex_Pass__c;
            oWrapper.validation = siteInfo.Validations__c;
            oWrapper.insurance = siteInfo.Insurance__c;
            oWrapper.monthlies = siteInfo.Monthlies__c;
            oWrapper.budgetId = siteInfo.Budget__c;
            oWrapper.budgetName = contentData.get(siteInfo.Budget__c);
            oWrapper.contractId = siteInfo.Contract__c;
            oWrapper.contractName = contentData.get(siteInfo.Contract__c);
            oWrapper.docId = siteInfo.Pl_Documents__c;
            oWrapper.docName = contentData.get(siteInfo.Pl_Documents__c);
            oWrapper.migrationofexisiting = siteInfo.Migration_of_exisiting_monthlies__c;
            oWrapper.monthliesId = siteInfo.Existing_Monthlies__c;
            oWrapper.monthliesName = contentData.get(siteInfo.Existing_Monthlies__c);
            oWrapper.totalTransient = siteInfo.Total_Transient__c;
            siteInfoWrapper.add(oWrapper);
        }
        System.debug('siteInfoWrapper==>'+siteInfoWrapper);
        return siteInfoWrapper;
    }
    /*wrapper class for parkLocWrapper details*/ 
    private class parkLocWrapper{
        // @AuraEnabled public string siteUrl{get;set;}
        @AuraEnabled public string transientPlatform{get;set;}
        @AuraEnabled public string transientSystemUsed{get;set;}
        @AuraEnabled public string Enforced{get;set;}
        @AuraEnabled public string flexPass{get;set;}
        @AuraEnabled public string validation{get;set;}
        @AuraEnabled public Boolean insurance{get;set;}
        @AuraEnabled public string monthlies{get;set;}
        @AuraEnabled public string budgetId{get;set;}
        @AuraEnabled public string budgetName{get;set;}
        @AuraEnabled public string contractId{get;set;}
        @AuraEnabled public string contractName{get;set;}
        @AuraEnabled public string docId{get;set;}
        @AuraEnabled public string docName{get;set;}
        @AuraEnabled public string migrationofexisiting{get;set;}
        @AuraEnabled public string monthliesId{get;set;}
        @AuraEnabled public string monthliesName{get;set;}
        @AuraEnabled public decimal totalTransient{get;set;}
    }
    @AuraEnabled
    public static List<Account> getAccountLists(String devName){
        return [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName =: devName AND Tenant_Name__c = 'Power Parking'];
    }
}
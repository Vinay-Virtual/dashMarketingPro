@IsTest
public class NewSiteInsAttachmentsTestController {
    @IsTest(SeeAllData=true)
    static void insuranceTest() {
        List<Site_Information__c> SI = [SELECT Id  FROM Site_Information__c WHERE Contract__c != '' LIMIT 1];
        if(SI.size() > 0) {
            List<Id> locId = new List<Id>();
            locId.add(SI[0].Id);
            NewSiteInsuranceAttachmentsController.sendInsuranceNotification(locId);
        } 
    }
}
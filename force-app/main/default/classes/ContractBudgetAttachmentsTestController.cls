@IsTest
public class ContractBudgetAttachmentsTestController {
    @IsTest(SeeAllData=true)
    static void notificationTest() {
        List<Site_Information__c> SI = [SELECT Id  FROM Site_Information__c WHERE Contract__c != '' AND Budget__c != '' LIMIT 1];
        if(SI.size() > 0) {
            List<Id> locId = new List<Id>();
            locId.add(SI[0].Id);
            ContractBudgetAttachmentsController.sendContactBudgetNotification(locId);
        } 
    }
}
public with sharing class RelatedLeadListOnContactController {
    @AuraEnabled
    public static Integer countTotalLeadList(String contactId){
        List<AggregateResult> contList = [SELECT count(Id) totals FROM Lead WHERE ConvertedContactId=: contactId];
        system.debug('contList=>'+contList);
        Integer totalSubs = 0;
        for(AggregateResult tot:contList){
            totalSubs = (Integer)tot.get('totals');
        }
        system.debug('totalSubs=>'+totalSubs);
        return totalSubs;
    }

    @AuraEnabled
    /** Get Leads List */
    public static List <Lead> getLeadList(Integer offsetRecords, String contactId) {
        List<Lead> leadList = [SELECT Id, Email, Name, Company, Parking_Location__r.Name,of_Spaces__c FROM Lead WHERE ConvertedContactId =: contactId ORDER BY CreatedDate desc LIMIT 100 OFFSET :offsetRecords];
        system.debug('leadList=>'+leadList);
        return leadList;
    }
}
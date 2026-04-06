public with sharing class OpportunityTriggerHandlerT {
    public static void handleTrigger(List<Oportunity> newOpp, Map<Id, Opportunity> oldOpp, Boolean isInsert, Boolean isUpdate, Boolean isDelete, Boolean isUndelete){
        if(isInsert || isUpdate || isUndelete){
            updateAccountTotalOpportunityAmount(newOpp);
        } else if(isDelete){
            updateAccountTotalOpportunityAmount(getClosedWon(oldOpp));
        }
    }

    private static List<Opportunity> getClosedWon(List<Opportunity> opportunities){
        List<Opportunity> closedWonOpp = new List<Opportunity>();
        for(List<Opportunity> opp: opportunities){
            if(opp.StageName == 'Closed Won'){
                closedWonOpp.add(opp);
            }
        }
        return closedWonOpp;
    }

    private static void updateAccountTotalOpportunityAmount(List<Opportunity> opportunities){
        Set<Id> accountIds = new Set<Id>();
        for(List<Opportunity> opp: opportunities){
            accountsIds.add(opp.AccountId);
        }

        Map<Id, Decimal> accTotal = new Map<Id, Decimal>();
        for(AggregateResult arr : [
            Select AccountId accId, Sum(Amount) amt FROM Opportunity WHERE Id IN: accountIds AND StageName = 'Closed Won'  GROUP BY AccountId])
        {
            accTotal.put((Id)arr.get('accId'), (Decimal)arr.get('amt'));
        } 

        List<Account> accountsToUpdate = new List<Account>();
        for (Id accId : accToTotal.keySet()) {
            accountsToUpdate.add(new Account(
                Id = accId,
                TotalOpportunityAmount__c = accToTotal.get(accId)
            ));
        }

        update accountsToUpdate;
    }

}
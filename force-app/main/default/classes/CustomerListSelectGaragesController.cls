public with sharing class CustomerListSelectGaragesController {
    @AuraEnabled
    public static Integer countTotalContactList(String stateVal, String locVal, String productVal,String searchVal){
        String soqlQuery = 'SELECT count(Id) totals FROM CHRGFYNG__Chargify_subscription__c WHERE';
        if(stateVal != 'all'){
            soqlQuery += ' CHRGFYNG__State__c =: stateVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(productVal != 'all'){
            soqlQuery += ' Id IN (SELECT CHRGFYNG__Chargify_subscription__c FROM CHRGFYNG__Chargify_subscription_components__c WHERE CHRGFYNG__Product__r.Name =: productVal) AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (CHRGFYNG__Contact__r.Name LIKE :searchVal OR CHRGFYNG__Contact__r.Email LIKE :searchVal OR CHRGFYNG__Contact__r.Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' CHRGFYNG__Contact__c != null AND CHRGFYNG__Contact__r.Tenant_Name__c = \'Select Garages\'';
        system.debug('soqlQuery=>'+soqlQuery);
        List<AggregateResult> contList = Database.query(soqlQuery);
        system.debug('contList=>'+contList);
        Integer totalSubs = 0;
        for(AggregateResult tot:contList){
            totalSubs = (Integer)tot.get('totals');
        }
        system.debug('totalSubs=>'+totalSubs);
        return totalSubs;
    }

    @AuraEnabled
    public static List<Site_Information__c> parkingLocationList(){
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Select Garages' AND Stage__c = 'Active Contract' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    public static List<String> productsList(){
        List<AggregateResult> subsComp = [SELECT CHRGFYNG__Product__r.Name name FROM CHRGFYNG__Chargify_subscription_components__c WHERE CHRGFYNG__Product__c != null GROUP BY CHRGFYNG__Product__r.Name ORDER By CHRGFYNG__Product__r.Name ASC];
        List<String> productList = new List<String>();
        for(AggregateResult ag: subsComp){
            productList.add((String)ag.get('name'));
        }
        system.debug(productList);
        return productList;
    }

    @AuraEnabled
    public static List <listViewWrapper> getContactList(Integer offsetRecords, String stateVal, String locVal, String productVal, String searchVal) {
        system.debug('productVal==>'+productVal);
        List<String> excludedProduct = new List<String>{'Convenience Fee'};
        String soqlQuery = 'SELECT CHRGFYNG__Contact__c, CHRGFYNG__Contact__r.Name, CHRGFYNG__Contact__r.Email, CHRGFYNG__Contact__r.Phone, Name, Parking_Location__r.Name,CHRGFYNG__State__c, Parking_Location__c, CHRGFYNG__Activated_at__c, CHRGFYNG__Canceled_at__c, (SELECT Id, CHRGFYNG__Product__r.Name FROM CHRGFYNG__Chargify_subscription_components__r WHERE CHRGFYNG__Product__c != null) FROM CHRGFYNG__Chargify_subscription__c WHERE';
        if(stateVal != 'all'){
            soqlQuery += ' CHRGFYNG__State__c =: stateVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(productVal != 'all'){
            soqlQuery += ' Id IN (SELECT CHRGFYNG__Chargify_subscription__c FROM CHRGFYNG__Chargify_subscription_components__c WHERE CHRGFYNG__Product__r.Name =: productVal) AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (CHRGFYNG__Contact__r.Name LIKE :searchVal OR CHRGFYNG__Contact__r.Email LIKE :searchVal OR CHRGFYNG__Contact__r.Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' CHRGFYNG__Contact__c != null AND CHRGFYNG__Contact__r.Tenant_Name__c = \'Select Garages\' ORDER BY CHRGFYNG__Activated_at__c desc NULLS LAST LIMIT 100 OFFSET :offsetRecords';
        List<CHRGFYNG__Chargify_subscription__c> contList = Database.query(soqlQuery);
        system.debug('contList==>'+contList);

        // Site mySite = [select Id from Site where Name = 'Power_Parking'];
        // SiteDetail mySiteDetail = [select SecureURL from SiteDetail where DurableId = :mySite.Id];
        // System.debug(mySiteDetail.SecureURL);
        List<listViewWrapper> oListViewWrapper = new List<listViewWrapper>();
        for(CHRGFYNG__Chargify_subscription__c ccs:contList){
            listViewWrapper oWrapper = new listViewWrapper();
            // oWrapper.siteUrl = mySiteDetail.SecureURL+'/s/contact/'+ccs.CHRGFYNG__Contact__c;
            oWrapper.contactId = ccs.CHRGFYNG__Contact__c;
            oWrapper.contactName = ccs.CHRGFYNG__Contact__r.Name;
            oWrapper.contactEmail = ccs.CHRGFYNG__Contact__r.Email;
            oWrapper.contactPhone = ccs.CHRGFYNG__Contact__r.Phone;
            oWrapper.subsName = ccs.Name;
            oWrapper.parkingLocation = ccs.Parking_Location__r.Name;
            oWrapper.subsState = ccs.CHRGFYNG__State__c;
            if(ccs.CHRGFYNG__Activated_at__c != null){
                Datetime myDT = ccs.CHRGFYNG__Activated_at__c;
                String activatedAt = myDT.format('MMMM d, yyyy');
                oWrapper.activatedAt = activatedAt;
            }
            if(ccs.CHRGFYNG__Canceled_at__c != null){
                Datetime cancelDate = ccs.CHRGFYNG__Canceled_at__c;
                String canceledAt = cancelDate.format('MMMM d, yyyy');
                oWrapper.canceledAt = canceledAt;
            }
            List<String> compList = new List<String>();
            List<CHRGFYNG__Chargify_subscription_components__c> subsComponents = ccs.CHRGFYNG__Chargify_subscription_components__r;
            for(CHRGFYNG__Chargify_subscription_components__c subsComp:subsComponents){
                if(!excludedProduct.contains(subsComp.CHRGFYNG__Product__r.Name)){
                    compList.add(subsComp.CHRGFYNG__Product__r.Name);
                }
                //system.debug(CList.Id +'=='+subsComp.CHRGFYNG__Product__r.Name);
            }
            oWrapper.subComponents  = String.join(compList, ', ');
            oListViewWrapper.add(oWrapper);
        }
        return oListViewWrapper;

    }
    /*wrapper class to store listView details*/ 
    public class listViewWrapper{
        // @AuraEnabled public string siteUrl{get;set;}
        @AuraEnabled public string contactId{get;set;}
        @AuraEnabled public string contactName{get;set;}
        @AuraEnabled public string contactEmail{get;set;}
        @AuraEnabled public string contactPhone{get;set;}
        @AuraEnabled public string subsName{get;set;} 
        @AuraEnabled public string parkingLocation{get;set;} 
        @AuraEnabled public string subsState{get;set;}
        @AuraEnabled public string subComponents{get;set;} 
        @AuraEnabled public string activatedAt{get;set;} 
        @AuraEnabled public string canceledAt{get;set;} 
    }
}
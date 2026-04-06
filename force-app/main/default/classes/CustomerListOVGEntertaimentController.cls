public with sharing class CustomerListOVGEntertaimentController {
    @AuraEnabled
    public static Integer countTotalContactList(String stateVal, String locVal, String productVal,String searchVal){
        String soqlQuery = 'SELECT count(Id) totals FROM Parking_Monthly_Subscription__c WHERE';
        if(stateVal != 'all'){
            soqlQuery += ' Status__c =: stateVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(productVal != 'all'){
            soqlQuery += ' Id IN (SELECT Parking_Monthly_Subscription__c FROM Monthly_Subscription_Component__c WHERE Monthly_Rate__r.Name =: productVal) AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Contact__r.Email LIKE :searchVal OR Contact__r.Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' Contact__c != null AND Tenant_Name__c = \'OVG Entertainment\'';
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
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'OVG Entertainment' AND Stage__c = 'Active Contract' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    public static List<String> productsList(){
        List<AggregateResult> subsComp = [SELECT Parking_Product__r.Name name FROM Monthly_Subscription_Component__c WHERE Monthly_Rate__c != null AND Parking_Product__r.Tenant_Name__c = 'OVG Entertainment'  GROUP BY Parking_Product__r.Name ORDER By Parking_Product__r.Name ASC];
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
        String soqlQuery = 'SELECT Contact__c, Contact__r.Name, Contact__r.Email, Contact__r.Phone, Name, Parking_Location__r.Name,Status__c, Parking_Location__c, Start_Date__c, End_Date__c, (SELECT Id, Parking_Product__r.Name, Monthly_Rate__r.Name FROM Monthly_Subscription_Components__r WHERE Monthly_Rate__c != null) FROM Parking_Monthly_Subscription__c WHERE';
        if(stateVal != 'all'){
            soqlQuery += ' Status__c =: stateVal AND';
        }
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(productVal != 'all'){
            soqlQuery += ' Id IN (SELECT Parking_Monthly_Subscription__c FROM Monthly_Subscription_Component__c WHERE Monthly_Rate__r.Name =: productVal) AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Contact__r.Name LIKE :searchVal OR Contact__r.Email LIKE :searchVal OR Contact__r.Phone LIKE :searchVal) AND';
        }
        soqlQuery += ' Contact__c != null AND Tenant_Name__c = \'OVG Entertainment\' ORDER BY Start_Date__c desc NULLS LAST LIMIT 100 OFFSET :offsetRecords';
        List<Parking_Monthly_Subscription__c> contList = Database.query(soqlQuery);
        system.debug('contList==>'+contList);

        // Site mySite = [select Id from Site where Name = 'Power_Parking'];
        // SiteDetail mySiteDetail = [select SecureURL from SiteDetail where DurableId = :mySite.Id];
        // System.debug(mySiteDetail.SecureURL);
        List<listViewWrapper> oListViewWrapper = new List<listViewWrapper>();
        for(Parking_Monthly_Subscription__c ccs:contList){
            listViewWrapper oWrapper = new listViewWrapper();
            // oWrapper.siteUrl = mySiteDetail.SecureURL+'/s/contact/'+ccs.Contact__c;
            oWrapper.contactId = ccs.Contact__c;
            oWrapper.contactName = ccs.Contact__r.Name;
            oWrapper.contactEmail = ccs.Contact__r.Email;
            oWrapper.contactPhone = ccs.Contact__r.Phone;
            oWrapper.subsName = ccs.Name;
            oWrapper.parkingLocation = ccs.Parking_Location__r.Name;
            oWrapper.subsState = ccs.Status__c;
            if(ccs.Start_Date__c != null){
                Datetime myDT = ccs.Start_Date__c;
                String activatedAt = myDT.format('MMMM d, yyyy');
                oWrapper.activatedAt = activatedAt;
            }
            if(ccs.End_Date__c != null){
                Datetime cancelDate = ccs.End_Date__c;
                String canceledAt = cancelDate.format('MMMM d, yyyy');
                oWrapper.canceledAt = canceledAt;
            }
            List<String> compList = new List<String>();
            List<Monthly_Subscription_Component__c> subsComponents = ccs.Monthly_Subscription_Components__r;
            for(Monthly_Subscription_Component__c subsComp:subsComponents){
                compList.add(subsComp.Monthly_Rate__r.Name);
                //system.debug(CList.Id +'=='+subsComp.Parking_Product__c.Name);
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
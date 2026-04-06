public class AddSubscriptionProductController {
    @AuraEnabled
    public static List<Parking_Price_Book__c> getPriceBookList(String recordId){
        system.debug(recordId);
        List<Parking_Price_Book__c> priceBook;
        List<Parking_Monthly_Subscription__c> monthlySubscription = [SELECT Id, Tenant_Name__c, Parking_Location__c FROM Parking_Monthly_Subscription__c WHERE Id =: recordId LIMIT 1];
        if(monthlySubscription.size()>0){
            String locationId = monthlySubscription[0].Parking_Location__c;
            String tenantName = monthlySubscription[0].Tenant_Name__c;
            priceBook = [SELECT Id, Name,Tenant_Name__c  FROM Parking_Price_Book__c WHERE Parking_Location__c =: locationId AND Tenant_Name__c =: tenantName AND isActive__c = true];
        }
        system.debug(priceBook);
        return priceBook;
    }
    @AuraEnabled
    public static Map<String, Map<String,String>> getProductList(String priceBookId){
        List<RecordType> transRecordTypes = [SELECT Id FROM RecordType WHERE SObjectType = 'Parking_Product__c' AND DeveloperName LIKE '%Transient%'];

        List<Parking_Product__c> productList = [SELECT Id, Name,RecordType.Name,Price__c  FROM Parking_Product__c WHERE RecordTypeId NOT IN: transRecordTypes AND Parking_Price_Book__c =: priceBookId AND Active__c = true ];

        Map<String, Map<String,String>> productData = new Map<String, Map<String,String>>();
        Map<String, String> monthlyData = new Map<String, String>();
        Map<String, String> promoData = new Map<String, String>();
        for(Parking_Product__c prod: productList){
            system.debug(prod.RecordType.Name);
            if(prod.RecordType.Name.contains('Monthly Rate')){
                String id =  prod.Id +'=='+ prod.Price__c;
                monthlyData.put(id, prod.Name);
            } else {
                promoData.put(prod.Id, prod.Name);
            }
        }
        productData.put('monthlyData',monthlyData);
        productData.put('promoData',promoData);
        return productData;
    }

    @AuraEnabled
    public static List<Parking_Monthly_Subscription__c> getMonthlySubsList(){
        List<Parking_Monthly_Subscription__c> subsList = [SELECT Id, Name, Status__c, Tenant_Name__c FROM Parking_Monthly_Subscription__c WHERE Status__c =  'Active'];
        return subsList;
    }
    
}
public class GetPicklistValuesController {
    @AuraEnabled
    public static List<Picklist_Filter__c> getPickLists(String objName, String recordType){
        String fields;
        if(objName == 'Lead'){
            fields = 'Lead_Source__c, Lead_Status__c';
            if(recordType == 'BEX Parking'){
                fields += ',Lead_New_Product_Interest__c';
            }
            if(recordType == 'Millennium Garages' || recordType == 'Denison'){
                fields += ',Lead_Form_Product__c';
            }
        }
        if(objName == 'Transaction'){
            fields = 'Transaction_Source__c';
            if(recordType == 'Power Parking' || recordType == 'Interstate Parking'){
                fields += ',Transaction_Frequency__c';
            }
        }
        if(objName == 'Parking Location'){
            fields = 'Location_City__c';
        }
        String query = 'SELECT ' + fields + ' FROM Picklist_Filter__c WHERE Object_Name__c =: objName AND Record_Type__c =: recordType';
        List<SObject> getPick = Database.query(query);
        system.debug('+++getPick==>'+getPick);
        return getPick;
    }
}
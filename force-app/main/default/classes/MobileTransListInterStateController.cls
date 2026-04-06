public class MobileTransListInterStateController {
    @AuraEnabled
    public static Integer countTotalTransList(String locVal, String searchVal, String dateVal, String transactionDate, String frequancyVal, String sourceVal, String regionVal, Boolean monthly){
        //system.debug(searchVal+'=='+locVal +'=='+dateVal + '=='+ transactionDate +'=='+frequancyVal+'=='+sourceVal);
        system.debug(regionVal);
        String soqlQuery = 'SELECT count(Id) totals FROM Mobile_Transaction2__c WHERE';
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Event_Name__c LIKE :searchVal OR Name LIKE :searchVal OR Contact__r.Name LIKE :searchVal OR Vehicle_Plate__c LIKE :searchVal) AND';
        }
        if(dateVal != 'all'){
            if(dateVal == 'TODAY'){
                soqlQuery += ' Transaction_Date__c = TODAY AND';
            }
            if(dateVal == 'YESTERDAY'){
                soqlQuery += ' Transaction_Date__c = YESTERDAY AND';
            }
            else if(dateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(dateVal == 'This_Month'){
                soqlQuery += ' Transaction_Date__c = THIS_MONTH AND';
            }
            else if(dateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().month();
                //system.debug(year+'=='+month);
                if(month == 1){
                    month = 12;
                    year = year - 1;
                } 
                else {
                    year = year;
                    month = System.today().addMonths(-1).month();
                }
                soqlQuery += ' CALENDAR_MONTH(Transaction_Date__c) =: month AND CALENDAR_YEAR(Transaction_Date__c) =:year AND';
            }
        }
        if(sourceVal != 'all'){
            soqlQuery += ' Source__c =: sourceVal AND';
        }
        if(monthly == true){
            if(transactionDate != null && transactionDate != ''){
                system.debug('transactionDate==>'+transactionDate);
                String transactionDateS = String.valueOf(transactionDate);
                Date transactionDateVal = Date.valueOf(transactionDateS);
                soqlQuery += ' DAY_ONLY(Start_Time__c) =: transactionDateVal AND';
            }
        } else {
            if(transactionDate != null && transactionDate != ''){
                Date transactionDateVal = date.valueOf(transactionDate);
                soqlQuery += ' Transaction_Date__c =: transactionDateVal AND';
            }
        }
        if(frequancyVal != 'all'){
            soqlQuery += ' Contact__r.Frequency__c =: frequancyVal AND';
        }
        if(regionVal != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: regionVal AND';
        }
        soqlQuery += ' Monthly__c =: monthly AND';
        soqlQuery += ' Tenant_Name__c = \'Interstate Parking\'';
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
        List<Site_Information__c> locationslist = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Interstate Parking' ORDER BY Name ASC];
        return locationslist;
    }

    @AuraEnabled
    public static List <Mobile_Transaction2__c> getMobTransList(Integer offsetRecords, String locVal, String searchVal,String dateVal,String transactionDate, String frequancyVal, String sourceVal, String regionVal, Boolean monthly) {
        system.debug(searchVal+'=='+locVal +'=='+dateVal + '==' +transactionDate + '==' + frequancyVal + '==' + sourceVal + '==' + regionVal);
        String soqlQuery = 'SELECT Contact__r.Name, Contact__r.Email, Contact__r.Frequency__c, Name, Parking_Location__r.Name, Event_Name__c, Transaction_Date__c, Vehicle_Plate__c, Paid_Amount__c, Source__c, Parking_Location__r.Region_Val__c,Monthly__c,Start_Time__c FROM Mobile_Transaction2__c WHERE';
        if(locVal != 'all'){
            soqlQuery += ' Parking_Location__c =: locVal AND';
        }
        if(searchVal != '' && searchVal != null){
            searchVal = searchVal+'%';
            soqlQuery += ' (Event_Name__c LIKE :searchVal OR Name LIKE :searchVal OR Contact__r.Name LIKE :searchVal OR Vehicle_Plate__c LIKE :searchVal) AND';
        }
        if(dateVal != 'all'){
            if(dateVal == 'TODAY'){
                soqlQuery += ' Transaction_Date__c = TODAY AND';
            }
            if(dateVal == 'YESTERDAY'){
                soqlQuery += ' Transaction_Date__c = YESTERDAY AND';
            }
            else if(dateVal == 'LAST_N_DAYS:7'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:7 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:60'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:60 AND';
            }
            else if(dateVal == 'LAST_N_DAYS:90'){
                soqlQuery += ' Transaction_Date__c >= LAST_N_DAYS:90 AND';
            }
            else if(dateVal == 'This_Month'){
                soqlQuery += ' Transaction_Date__c = THIS_MONTH AND';
            }
            else if(dateVal == 'Last_Month'){
                Integer year = System.today().year();
                Integer month = System.today().month();
                //system.debug(year+'=='+month);
                if(month == 1){
                    month = 12;
                    year = year - 1;
                } 
                else {
                    year = year;
                    month = System.today().addMonths(-1).month();
                }
                soqlQuery += ' CALENDAR_MONTH(Transaction_Date__c) =: month AND CALENDAR_YEAR(Transaction_Date__c) =:year AND';
            }
        }
        if(sourceVal != 'all'){
            soqlQuery += ' Source__c =: sourceVal AND';
        }
        if(monthly == true){
            if(transactionDate != null && transactionDate != ''){
                system.debug('transactionDate==>'+transactionDate);
                //system.debug(String.valueOf(transactionDate));
                String transactionDateS = String.valueOf(transactionDate);
                Date transactionDateVal = Date.valueOf(transactionDateS);
                soqlQuery += ' DAY_ONLY(Start_Time__c) =: transactionDateVal AND';
            }
        } else {
            if(transactionDate != null && transactionDate != ''){
                Date transactionDateVal = date.valueOf(transactionDate);
                soqlQuery += ' Transaction_Date__c =: transactionDateVal AND';
            }
        }
        if(frequancyVal != 'all'){
            soqlQuery += ' Contact__r.Frequency__c =: frequancyVal AND';
        }
        if(regionVal != 'all'){
            soqlQuery += ' Parking_Location__r.Region_Val__c =: regionVal AND';
        }
        soqlQuery += ' Monthly__c =: monthly AND';
        soqlQuery += ' Tenant_Name__c = \'Interstate Parking\' ORDER BY CreatedDate desc LIMIT 100 OFFSET :offsetRecords';
        system.debug(soqlQuery);
        List<Mobile_Transaction2__c> mobTrans = Database.query(soqlQuery);
        system.debug('mobTrans==>'+mobTrans);
        return mobTrans;

    }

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
    public static List<Picklist_Filter__c> getFilterData(String objName, String recordType){
        return GetPicklistValuesController.getPickLists(objName, recordType);
    }
}
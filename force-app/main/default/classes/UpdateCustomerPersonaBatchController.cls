global class UpdateCustomerPersonaBatchController implements Database.Batchable<sObject>{
    global Database.QueryLocator start(Database.BatchableContext BC){
        String type = 'Power Parking';
        String query = 'SELECT Id, Name, Persona__c,Commuter__c,Morning_Parker__c,Midday_Parker__c,Evening_Parker__c,Weekend_Morning__c,Weekend_Evening__c FROM Contact WHERE Tenant_Name__c =: type AND Persona__c = null AND (Commuter__c = true OR Morning_Parker__c = true OR Midday_Parker__c = true OR Evening_Parker__c = true OR Weekend_Morning__c = true OR Weekend_Evening__c = true ) ';
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Contact> conList){
        for(Contact contData:conList){
            String personaVal = '';
            if(contData.Commuter__c){
                personaVal += 'Commuter,';
            }
            if(contData.Morning_Parker__c){
                personaVal += 'Morning Parker,';
            }
            if(contData.Midday_Parker__c){
                personaVal += 'Midday Parker,';
            }
            if(contData.Evening_Parker__c){
                personaVal += 'Evening Parker,';
            }
            if(contData.Weekend_Morning__c){
                personaVal += 'Weekend Morning,';
            }
            if(contData.Weekend_Evening__c){
                personaVal += 'Weekend Evening';
            }
            if (personaVal.endsWith(',')) {
                personaVal = personaVal.substring(0, personaVal.length() - 1);
            }
            contData.Persona__c = personaVal;
        }
        UPDATE conList;
    }

    global void finish(Database.BatchableContext BC){
        system.debug('done');       
    }
}
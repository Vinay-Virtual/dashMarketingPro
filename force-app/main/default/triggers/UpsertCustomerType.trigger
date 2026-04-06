trigger UpsertCustomerType on Contact (before insert, before update) {
    if(Trigger.isBefore){
        if(Trigger.isInsert || Trigger.isUpdate){
            for(Contact contData:Trigger.new){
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
                else {
                    personaVal= 'Null';
                }
                contData.Persona__c = personaVal;
            }
        }
    } 
}
global class ConvertLeadForMobileTransactionBatch implements Database.Batchable<SObject> {
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Date todayDate = Date.newInstance(2024, 11, 26);
        //Date todayDate = System.today();
        //system.debug(todayDate);
        String query = 'SELECT Id, Contact__c, Contact__r.Name, Contact__r.Normalised_Phone__c, Contact__r.Normalised_MobilePhone__c, Contact__r.Email, Contact__r.AccountId,  Tenant_Name__c, Start_Time__c, Transaction_Date__c FROM Mobile_Transaction2__c WHERE Monthly__c = true AND Contact__r.AccountId!= null AND CreatedDate = LAST_N_DAYS:1 ORDER BY Start_Time__c, Transaction_Date__c DESC';
        //String query = 'SELECT Id, Contact__c, Contact__r.Name, Contact__r.Normalised_Phone__c, Contact__r.Normalised_MobilePhone__c, Contact__r.Email, Contact__r.AccountId,  Tenant_Name__c, Start_Time__c, Transaction_Date__c FROM Mobile_Transaction2__c WHERE Monthly__c = true';
        //system.debug('query==>'+query);
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Mobile_Transaction2__c> transactions){
        //system.debug('transactions==>'+transactions);
        Map<String, Mobile_Transaction2__c> conEmails = new Map<String, Mobile_Transaction2__c>();
        Map<String, Mobile_Transaction2__c> conPhones = new Map<String, Mobile_Transaction2__c>();
        Map<String, Mobile_Transaction2__c> conMobPhones = new Map<String, Mobile_Transaction2__c>();
        for(Mobile_Transaction2__c trans : transactions){
            //system.debug(trans.Id);
            if(trans.Contact__r.Email != null && !conEmails.containsKey(trans.Contact__r.Email)){
                conEmails.put(trans.Contact__r.Email, trans);
            }
            if(trans.Contact__r.Normalised_Phone__c != null && !conPhones.containsKey(trans.Contact__r.Normalised_Phone__c)){
                conPhones.put(trans.Contact__r.Normalised_Phone__c, trans);
                system.debug('phone==>'+trans.Contact__r.Normalised_Phone__c);
            }
            if(trans.Contact__r.Normalised_MobilePhone__c != null && !conMobPhones.containsKey(trans.Contact__r.Normalised_MobilePhone__c)){
                conMobPhones.put(trans.Contact__r.Normalised_MobilePhone__c, trans);
            }
        }
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        List<Database.LeadConvert> leadConvertList = new List<Database.LeadConvert>();
        Set<String> leadToConvert = new Set<String>();

        /** Get all leads having contact emails, phone and mobile phone and not yet converted*/
        List<Lead> leadsData = [SELECT Id, Name, Email, Secondary_Email__c, Normalised_Phone__c, Normalised_MobilePhone__c, Tenant_Name__c, CreatedDate FROM Lead WHERE IsConverted = false AND (Email IN: conEmails.keySet() OR Secondary_Email__c IN: conEmails.keySet() OR Normalised_Phone__c IN:conPhones.keySet() OR Normalised_MobilePhone__c IN:conMobPhones.keySet())];
        system.debug('leadsData==>'+leadsData);
        for(Lead lead: leadsData){
            Mobile_Transaction2__c transData;
            Boolean allowConversion = false; 
            Date createdDateOnly;
            Date mobDate; 
            if(conEmails.containsKey(lead.Secondary_Email__c) && lead.Secondary_Email__c != null){
                transData = conEmails.get(lead.Secondary_Email__c);
                createdDateOnly = lead.CreatedDate.date();
                if(transData.Start_Time__c != null){
                    mobDate = transData.Start_Time__c.date();    
                } else {
                    mobDate = transData.Transaction_Date__c;
                }
                if(mobDate != null && mobDate >= createdDateOnly && transData.Tenant_Name__c == lead.Tenant_Name__c){
                    allowConversion = true;
                    system.debug('Email Exist==='+transData.Id+'==Name==>'+lead.Name +'==='+ 'Email==>'+lead.Secondary_Email__c +'==='+ 'Lead Tenant==>'+lead.Tenant_Name__c +'=== Trans Tenant =='+ transData.Tenant_Name__c +'==='+ 'Start_Time__c==>'+mobDate+'==='+ 'CreatedDate==>'+createdDateOnly);
                }
            }
            else if(conEmails.containsKey(lead.Email) && lead.Email != null){
                transData = conEmails.get(lead.Email);
                createdDateOnly = lead.CreatedDate.date();
                if(transData.Start_Time__c != null){
                    mobDate = transData.Start_Time__c.date();    
                } else {
                    mobDate = transData.Transaction_Date__c;
                }
                if(mobDate != null && mobDate >= createdDateOnly && transData.Tenant_Name__c == lead.Tenant_Name__c){
                    allowConversion = true;
                    system.debug('Email Exist==='+transData.Id+'==Name==>'+lead.Name +'==='+ 'Email==>'+lead.Email +'==='+ 'Lead Tenant==>'+lead.Tenant_Name__c +'=== Trans Tenant =='+ transData.Tenant_Name__c +'==='+ 'Start_Time__c==>'+mobDate+'==='+ 'CreatedDate==>'+createdDateOnly);
                }
            }
            /** Compare if lead Phone or Mobile Phone match with Contact Phone field */
            else if((conPhones.containsKey(lead.Normalised_Phone__c) && lead.Normalised_Phone__c != null) || (conPhones.containsKey(lead.Normalised_MobilePhone__c) && lead.Normalised_MobilePhone__c != null)){
                system.debug(lead.Normalised_Phone__c +'==='+lead.Normalised_MobilePhone__c);
                if(conPhones.containsKey(lead.Normalised_Phone__c)){
                    transData = conPhones.get(lead.Normalised_Phone__c);
                } else if(conPhones.containsKey(lead.Normalised_MobilePhone__c)){
                    transData = conPhones.get(lead.Normalised_MobilePhone__c);
                }       
                system.debug('transData==>'+transData);
                system.debug('lead==>'+lead);
                createdDateOnly = lead.CreatedDate.date();
                if(transData.Start_Time__c != null){
                    mobDate = transData.Start_Time__c.date();    
                } else {
                    mobDate = transData.Transaction_Date__c;
                }
                if(mobDate != null && mobDate >= createdDateOnly && transData.Tenant_Name__c == lead.Tenant_Name__c){
                    allowConversion = true;
                    system.debug('Phone Exist==='+transData.Id+'==Name==>'+lead.Name +'==='+ 'Email==>'+lead.Email +'==='+ 'Lead Tenant==>'+lead.Tenant_Name__c +'=== Trans Tenant =='+ transData.Tenant_Name__c +'==='+ 'Start_Time__c==>'+mobDate+'==='+ 'CreatedDate==>'+createdDateOnly);
                }
            }
            /** Compare if lead Phone or Mobile Phone match with Contact Mobile Phone field */
            else if((conMobPhones.containsKey(lead.Normalised_Phone__c) && lead.Normalised_Phone__c != null) || (conMobPhones.containsKey(lead.Normalised_MobilePhone__c) && lead.Normalised_MobilePhone__c != null)){
                if(conMobPhones.containsKey(lead.Normalised_Phone__c)){
                    transData = conMobPhones.get(lead.Normalised_Phone__c);
                } else if(conMobPhones.containsKey(lead.Normalised_MobilePhone__c)){
                    transData = conMobPhones.get(lead.Normalised_MobilePhone__c);
                }                
                createdDateOnly = lead.CreatedDate.date();
                if(transData.Start_Time__c != null){
                    mobDate = transData.Start_Time__c.date();    
                } else {
                    mobDate = transData.Transaction_Date__c;
                }
                if(mobDate != null && mobDate >= createdDateOnly && transData.Tenant_Name__c == lead.Tenant_Name__c){
                    allowConversion = true;
                    system.debug('Phone Exist==='+transData.Id+'==Name==>'+lead.Name +'==='+ 'Email==>'+lead.Email +'==='+ 'Lead Tenant==>'+lead.Tenant_Name__c +'=== Trans Tenant =='+ transData.Tenant_Name__c +'==='+ 'Start_Time__c==>'+mobDate+'==='+ 'CreatedDate==>'+createdDateOnly);
                }
            }
            if(allowConversion){
                if(!leadToConvert.contains(lead.Id)){
                    Database.LeadConvert leadConverter = new Database.LeadConvert();
                    leadConverter.setLeadId(lead.Id);
                    leadConverter.setConvertedStatus(convertStatus.MasterLabel);
                    leadConverter.setDoNotCreateOpportunity(true);
                    leadConverter.setContactId(transData.Contact__c);
                    leadConverter.setAccountId(transData.Contact__r.AccountId);
                    leadConvertList.add(leadConverter);
                    leadToConvert.add(lead.Id);
                    system.debug('leadToConvert==>'+leadToConvert);
                }                
            }
        }

        // Convert the leads using the Database.convertLead method
        if (!leadConvertList.isEmpty()) {
            List<Database.LeadConvertResult> results = Database.convertLead(leadConvertList, false);
            // Loop through the results and check for success
            for (Database.LeadConvertResult result : results) {
                if (result.isSuccess()) {
                    System.debug('Lead conversion successful for Lead ID: ' + result.getLeadId());
                } else {
                    System.debug('Lead conversion failed for Lead ID: ' + result.getLeadId() + '. Error: ' + result.getErrors());
                }
            }
        } else {
            System.debug('No leads to convert.');
        }
    }

    global void finish(Database.BatchableContext BC){
        system.debug('Lead converted successfully!');  
    }
}
/* RUN
    ConvertLeadForMobileTransactionBatch be = new ConvertLeadForMobileTransactionBatch();
    database.executeBatch(be);
*/
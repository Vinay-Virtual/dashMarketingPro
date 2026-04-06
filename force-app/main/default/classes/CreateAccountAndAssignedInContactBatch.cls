global class CreateAccountAndAssignedInContactBatch implements Database.Batchable<SObject> {
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'Select Id, Name, Type_of_Tenant_Data__c, Tenant_Name__c, Power_Parking__c, Olympia_Parking__c, BEX_Parking__c, OVG__c, Interstate_Parking__c, Legacy_Parking__c, Select_Garages__c, Park1_Chicago__c, ParkX__c, Riverside__c, Denison__c, Millennium_Garages__c, Nationwide_Parking__c, One_Parking__c, Driva_Parking__c, AccountId From Contact Where AccountId = null';
        return Database.getQueryLocator(query);
    }


    global void execute(Database.BatchableContext BC, List<Contact> contactList){
        /** Get Contact Name to check existing Account or create new if not exist */
        Map<String, Contact> conNames = new Map<String, Contact>();
        for(Contact con:contactList){
            conNames.put(con.Name, con);
        }

        
        List<Account> accToUpdate = new List<Account>();
        Map<String, String> existingAccounts = new Map<String, String>();
        for(Account acc: [Select Id, Name, Type_of_Tenant_Data__c, Tenant_Name__c, Power_Parking__c, Olympia_Parking__c, BEX_Parking__c, OVG__c, Interstate_Parking__c, Legacy_Parking__c, Select_Garages__c, Park1_Chicago__c, ParkX__c, Riverside__c, Denison__c, Millennium_Garages__c, Nationwide_Parking__c, One_Parking__c, Driva_Parking__c From Account Where Name IN: conNames.keySet()]){
            existingAccounts.put(acc.Name, acc.Id);
            Boolean isUpdated = false;
            if(conNames.containsKey(acc.Name)){
                Contact con = conNames.get(acc.Name);
                if(acc.Tenant_Name__c == null){
                    acc.Type_of_Tenant_Data__c = con.Type_of_Tenant_Data__c;
                    acc.Tenant_Name__c = con.Tenant_Name__c;
                    isUpdated = true;
                }
                if(acc.Power_Parking__c == false && con.Power_Parking__c == true){
                    acc.Power_Parking__c = con.Power_Parking__c;
                    isUpdated = true;
                }
                if(acc.Olympia_Parking__c == false && con.Olympia_Parking__c == true){
                    acc.Olympia_Parking__c = con.Olympia_Parking__c;
                    isUpdated = true;
                }
                if(acc.BEX_Parking__c == false && con.BEX_Parking__c == true){
                    acc.BEX_Parking__c = con.BEX_Parking__c;
                    isUpdated = true;
                }
                if(acc.OVG__c == false && con.OVG__c == true){
                    acc.OVG__c = con.OVG__c;
                    isUpdated = true;
                }
                if(acc.Interstate_Parking__c == false && con.Interstate_Parking__c == true) {
                    acc.Interstate_Parking__c = con.Interstate_Parking__c;
                    isUpdated = true;
                }
                if(acc.Legacy_Parking__c == false && con.Legacy_Parking__c == true) {
                    acc.Legacy_Parking__c = con.Legacy_Parking__c;
                    isUpdated = true;
                }
                if(acc.Select_Garages__c == false && con.Select_Garages__c == true) {
                    acc.Select_Garages__c = con.Select_Garages__c;
                    isUpdated = true;
                }
                if(acc.Park1_Chicago__c == false && con.Park1_Chicago__c == true) {
                    acc.Park1_Chicago__c = con.Park1_Chicago__c;
                    isUpdated = true;
                }
                if(acc.ParkX__c == false && con.ParkX__c == true) { 
                    acc.ParkX__c = con.ParkX__c;
                    isUpdated = true;
                }
                if(acc.Riverside__c == false && con.Riverside__c == true){
                    acc.Riverside__c = con.Riverside__c;
                    isUpdated = true;
                }
                if(acc.Denison__c == false && con.Denison__c == true) {
                    acc.Denison__c = con.Denison__c;
                    isUpdated = true;
                }
                if(acc.Millennium_Garages__c == false && con.Millennium_Garages__c == true) {
                    acc.Millennium_Garages__c = con.Millennium_Garages__c;
                    isUpdated = true;
                }
                if(acc.Nationwide_Parking__c == false && con.Nationwide_Parking__c == true) {
                    acc.Nationwide_Parking__c = con.Nationwide_Parking__c;
                    isUpdated = true;
                }
                if(acc.One_Parking__c == false && con.One_Parking__c == true) {
                    acc.One_Parking__c = con.One_Parking__c;
                    isUpdated = true;
                }
                if(acc.Driva_Parking__c == false && con.Driva_Parking__c == true) {
                    acc.Driva_Parking__c = con.Driva_Parking__c;
                    isUpdated = true;
                }
                if(isUpdated == true){
                    accToUpdate.add(acc);
                }
            }
        }
       
        /** Update Account records */
        if(accToUpdate.size()>0){
            Database.SaveResult[] accToUpdateList = Database.update(accToUpdate, false);
            for(Database.SaveResult sr : accToUpdateList){
                if (sr.isSuccess()) {
                    system.debug('###accToUpdate sr==>'+sr);
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Update Account fields: ' + err.getFields());
                    }
                }     
            } 
        }

        List<Account> accToInsert = new List<Account>();
        List<Contact> conToUpdate = new List<Contact>();
        for(Contact con:contactList){
            if(existingAccounts.containsKey(con.Name)){
                /** Update AccountId in Contact */    
                con.AccountId = existingAccounts.get(con.Name);
                conToUpdate.add(con);
            } else {
                Account acc = new Account();
                acc.Name = con.Name;
                acc.Type_of_Tenant_Data__c = con.Type_of_Tenant_Data__c;
                acc.Tenant_Name__c = con.Tenant_Name__c;
                acc.Power_Parking__c = con.Power_Parking__c;
                acc.Olympia_Parking__c = con.Olympia_Parking__c;
                acc.BEX_Parking__c = con.BEX_Parking__c;
                acc.OVG__c = con.OVG__c;
                acc.Interstate_Parking__c = con.Interstate_Parking__c;
                acc.Legacy_Parking__c = con.Legacy_Parking__c;
                acc.Select_Garages__c = con.Select_Garages__c;
                acc.Park1_Chicago__c = con.Park1_Chicago__c;
                acc.ParkX__c = con.ParkX__c;
                acc.Riverside__c = con.Riverside__c;
                acc.Denison__c = con.Denison__c;
                acc.Millennium_Garages__c = con.Millennium_Garages__c;
                acc.Nationwide_Parking__c = con.Nationwide_Parking__c;
                acc.One_Parking__c = con.One_Parking__c;
                acc.Driva_Parking__c = con.Driva_Parking__c;
                accToInsert.add(acc);
            }
        }

        Set<Id> accountIds = new Set<Id>();
        /** Insert Accounts */
        if(accToInsert.size()>0){
            Database.SaveResult[] accToInsertList = Database.insert(accToInsert, false);
            for(Database.SaveResult sr : accToInsertList){
                if (sr.isSuccess()) {
                    system.debug('###accToInsertList sr==>'+sr);
                    accountIds.add(sr.getId());
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Insert Account records: ' + err.getFields());
                    }
                }     
            } 
        }
        
        for(Account insertedAcc: [Select Id, Name From Account Where Id IN: accountIds]){
            if(conNames.containsKey(insertedAcc.Name)){
                conNames.get(insertedAcc.Name).AccountId = insertedAcc.Id;
                conToUpdate.add(conNames.get(insertedAcc.Name));
            }
        }

        /** Update Contacts */
        if(conToUpdate.size()>0){
            Database.SaveResult[] conToUpdateList = Database.update(conToUpdate, false);
            for(Database.SaveResult sr : conToUpdateList){
                if (sr.isSuccess()) {
                    system.debug('###conToUpdate sr==>'+sr);
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Update Contact Account Id: ' + err.getFields());
                    }
                }     
            } 
        }
    }

    global void finish(Database.BatchableContext BC){
        system.debug('Account created & Assigned successfully!');  
        ConvertLeadForMobileTransactionBatch be = new ConvertLeadForMobileTransactionBatch();
        database.executeBatch(be);
    }
}

/* RUN
    CreateAccountAndAssignedInContactBatch be = new CreateAccountAndAssignedInContactBatch();
    database.executeBatch(be);
*/
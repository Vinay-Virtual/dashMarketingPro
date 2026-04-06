public  class SyncOlympiaParkItController {

    @AuraEnabled
    public static Map<String, String> uploadActiveAccountCSV(String strfromlex) {
        Map<String, String> resultMap = new Map<String, String>();
        Map<String, Object> activeAccountData = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);

        /** Set Name and Email from CSV for Account & Contact*/
        List<String> accountNames = new List<String>();
        List<String> contEmails = new List<String>();
        for (String thiskey:activeAccountData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
            String name = (String)getCSVData.get('name');
            Map<String, String> fullName = getName(name);
            String email = ((String)getCSVData.get('email')).toLowerCase();
            accountNames.add(fullName.get('firstName')+' '+fullName.get('lastName'));
            contEmails.add(email);
        }

        /** Get Existing Account having same Name */
        List<Account> accountLists = [SELECT Id, Name FROM Account WHERE Name IN: accountNames];
        Map<String, Id> existingAccounts = new Map<String, Id>();
        for(Account accList: accountLists){
            existingAccounts.put(accList.Name,accList.Id);
        }

        /** If csv name already exist in account then Get Id otherwise Create */
        Set<Id> accountIds = new Set<Id>();
        List<Account> accToInsert = new List<Account>();
        for (String thiskey:activeAccountData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
            String name = (String)getCSVData.get('name');
            Map<String, String> fullName = getName(name);
            String accName = fullName.get('firstName')+' '+fullName.get('lastName');
            if(existingAccounts.containsKey(accName)){
                accountIds.add(existingAccounts.get(accname));
            }
            else {
                Account accInsert = new Account();
                accInsert.RecordTypeId = GetRecordTypeController.getRecordTypeId('Account','Olympia_Parking');
                accInsert.Name = accName;
                accInsert.Type_of_Tenant_Data__c = 'Parking';
                accInsert.Tenant_Name__c = 'Olympia Parking';
                accInsert.Olympia_Parking__c = true;                
                accToInsert.add(accInsert);
            }
        }
        if(accToInsert.size() > 0){
            Database.SaveResult[] srList = Database.insert(accToInsert, false);
            for(Database.SaveResult sr : srList){
                if (sr.isSuccess()) {
                    system.debug('sr==>'+sr);
                    accountIds.add(sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Account fields that affected this error: ' + err.getFields());
                    }
                }     
            }  
        }

        /*** Get Account List created from csv or existing  */
        List<Account> accountListsAfterInsert = [SELECT Id, Name FROM Account WHERE Id IN: accountIds];
        Map<String, Id> accountForContact = new Map<String, Id>();
        for(Account accList: accountListsAfterInsert){
            accountForContact.put(accList.Name,accList.Id);
        }

        /** Existing Contact having csv emails */
        Map<String, Id> existingContacts = new Map<String, Id>();
        List<Contact> getContacts = [SELECT Id, ParkIt_Id__c, AccountId, Name, FirstName, LastName, Email, Phone, Type_of_Tenant_Data__c, Tenant_Name__c, Olympia_Parking__c FROM Contact WHERE Email IN: contEmails];
        if(getContacts.size()>0){
            for(Contact contact: getContacts){
                existingContacts.put(contact.Email, contact.Id);
            }
        }

        /** If csv email already exist in contact then Get Id otherwise Create */
        Set<Id> contactIds = new Set<Id>();
        List<Contact> conToInsert = new List<Contact>();
        for (String thiskey:activeAccountData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
            String name = (String)getCSVData.get('name');
            Map<String, String> fullName = getName(name);
            String email = ((String)getCSVData.get('email')).toLowerCase();
            String phone = (String)getCSVData.get('phone');
            if(existingContacts.containsKey(email)){
                contactIds.add(existingContacts.get(email));
            }
            else {
                Contact conInsert = new Contact();
                conInsert.RecordTypeId = GetRecordTypeController.getRecordTypeId('Contact','Olympia_Parking');
                conInsert.FirstName = fullName.get('firstName');
                conInsert.LastName = fullName.get('lastName');
                conInsert.Email = email;
                conInsert.Phone = phone;
                conInsert.ParkIt_Id__c = getparkIt(name);
                conInsert.Type_of_Tenant_Data__c = 'Parking';
                conInsert.Tenant_Name__c = 'Olympia Parking';
                conInsert.Olympia_Parking__c = true;   
                conInsert.AccountId = accountForContact.get(fullName.get('firstName')+' '+fullName.get('lastName'));            
                conToInsert.add(conInsert);
            }
        }

        if(conToInsert.size() > 0){
            Database.SaveResult[] srList = Database.insert(conToInsert, false);
            for(Database.SaveResult sr : srList){
                if (sr.isSuccess()) {
                    system.debug('sr==>'+sr);
                    contactIds.add(sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Contact fields that affected this error: ' + err.getFields());
                    }
                }     
            }  
        }

        /*** Get Contact List created from csv or existing  */
        Map<String, Id> contactForLead = new Map<String, Id>();
        List<Contact> contactListsAfterInsert = [SELECT Id, ParkIt_Id__c, AccountId, Name, FirstName, LastName, Email, Phone, Type_of_Tenant_Data__c, Tenant_Name__c, Olympia_Parking__c FROM Contact WHERE Id IN: contactIds];
        for(Contact contact: contactListsAfterInsert){
            contactForLead.put(contact.Email, contact.Id);
        }
    
        /** Existing Lead having csv emails */
        Map<String, Lead> existingLeads = new Map<String, Lead>();
        List<Lead> getLeads = [SELECT id, FirstName, LastName, Name, Email, IsConverted FROM Lead WHERE Email IN: contactForLead.keySet() AND IsConverted = false];
        if(getLeads.size()>0){
            for(Lead lead: getLeads){
                existingLeads.put(lead.Email, lead);
            }
        }

        /*** Convert lead using existing Contact & Account */
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        List<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();
        for(Contact contact: contactListsAfterInsert){
            if(existingLeads.containsKey(contact.Email)){
                Database.LeadConvert lc = new Database.LeadConvert();
                lc.setLeadId(existingLeads.get(contact.Email).Id);
                lc.setConvertedStatus(convertStatus.MasterLabel);
                lc.setDoNotCreateOpportunity(TRUE);
                lc.setAccountId(contact.AccountId);
                lc.setContactId(contact.Id);
                leadConverts.add(lc);
            }
        }

        // Lead Conversion
        if(leadConverts.size()>0){
            Database.LeadConvertResult[] lcr;
            try{
                lcr = Database.convertLead(leadConverts);
                system.debug(lcr);
                for(Database.LeadConvertResult cr: lcr){
                    if(cr.isSuccess()){
                        system.debug(cr.getContactId() +'=='+ cr.isSuccess());
                        contactIds.add(cr.getContactId()); //Set Contact Id For subscription
                    }
                }
            }
            catch (DmlException e) {
                // Iterate through each result to handle any errors
                for (Database.LeadConvertResult result : lcr) {
                    if (!result.isSuccess()) {
                        // Check if the error is a duplicate error
                        for (Database.Error error : result.getErrors()) {
                            system.debug('error code==>'+error.getStatusCode());
                            System.debug('Duplicate detected: ' + error.getMessage());
                        }
                    }
                }
            }
        }
        
        /** Upsert ParkIt Subscriptions */ 
        if(contactIds.size()>0){
            Map<String, Id> parkingLocations = getParkingLocation();  //Get all Location records
            Map<String, Id> existingSubs = getAllSubscriptions();  //Get all Subscription records
            // Get Contact List related to CSV
            Map<String, Id> csvContacts = new Map<String, Id>();
            List<Contact> csvContactsList = [SELECT Id, ParkIt_Id__c,Name, FirstName, LastName, Email FROM Contact WHERE ID IN: contactIds];
            for(Contact contact: csvContactsList){
                csvContacts.put(contact.ParkIt_Id__c, contact.Id);
            }
            
            
            /** Subscription records as per csv. 
             * If subs related to that contact exist update Start Date, End Date and Method. 
             * Otherwise create new **/

            List<Parkit_Monthly_Subscription__c> subsToUpsert = new List<Parkit_Monthly_Subscription__c>();
            for (String thiskey:activeAccountData.keySet()) {
                Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
                String parkIt = getparkIt((String)getCSVData.get('name')); 
                String parkingLocation = parkingLocations.get((String)getCSVData.get('address'));
                Id subsId = existingSubs.get(parkIt);
                Parkit_Monthly_Subscription__c monthlySubs = new Parkit_Monthly_Subscription__c();
                if(parkingLocation != null && csvContacts.get(parkIt) != null){
                    if(subsId != null){
                        monthlySubs.Id = subsId;
                    } else {
                        monthlySubs.Parking_Location__c = parkingLocation;
                        monthlySubs.Contact__c = csvContacts.get(parkIt);
                    }   
                    if((String)getCSVData.get('startDate') != '0000-00-00'){
                        monthlySubs.Start_Date__c = dateFormat((String)getCSVData.get('startDate'));
                    } else {
                        monthlySubs.Start_Date__c = null;
                    }
                    if((String)getCSVData.get('endDate') != 'No End Date'){
                        monthlySubs.End_Date__c = dateFormat((String)getCSVData.get('endDate'));
                    } else {
                        monthlySubs.End_Date__c = null;
                    }
                    monthlySubs.Payment_Method__c = (String)getCSVData.get('method');
                    monthlySubs.Status__c = 'Active';
                    subsToUpsert.add(monthlySubs);
                }
            }
            //system.debug(JSON.serialize(subsToUpsert));
            if(subsToUpsert.size()>0){
                Database.upsertResult[] srList = Database.upsert(subsToUpsert, false);
                for(Database.upsertResult sr : srList){
                    if (sr.isSuccess()) {
                        system.debug('sr==>'+sr);
                    }
                    else {
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('The following error has occurred.');                    
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            System.debug('Parking Monthly Subscription fields that affected this error: ' + err.getFields());
                        }
                    }     
                } 
            }
        }
        
        resultMap.put('status', 'exist');
        return resultMap;
    }

    @AuraEnabled
    public static Map<String, String> uploadPastAccountCSV(String strfromlex) {
        Map<String, String> resultMap = new Map<String, String>();
        Map<String, Id> parkingLocations = getParkingLocation();
        Map<String, Id> existingSubs = getAllSubscriptions();
        List<Parkit_Monthly_Subscription__c> subToUpdate = new List<Parkit_Monthly_Subscription__c>();
        Map<String, Object> activeAccountData = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);
        for (String thiskey:activeAccountData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
            String name = (String)getCSVData.get('name');
            String parkItNumber = getparkIt(name);
            if(parkItNumber != null){ //Email Exist
                Id subsId = existingSubs.get(parkItNumber);
                if(subsId != null){
                    Parkit_Monthly_Subscription__c monSubs = new Parkit_Monthly_Subscription__c();
                    monSubs.Id = subsId;
                    if((String)getCSVData.get('startDate') != '0000-00-00'){
                        monSubs.Start_Date__c = dateFormat((String)getCSVData.get('startDate'));
                    } else {
                        monSubs.Start_Date__c = null;
                    }
                    if((String)getCSVData.get('endDate') != 'No End Date'){
                        monSubs.End_Date__c = dateFormat((String)getCSVData.get('endDate'));
                    } else {
                        monSubs.End_Date__c = null;
                    }
                    String status = 'Past';
                    if((String)getCSVData.get('status') == 'deny'){
                        status = 'Denied';
                    }
                    monSubs.Status__c = status;
                    subToUpdate.add(monSubs);
                }
            } 
        }
        if(subToUpdate.size()>0){
            //system.debug('subToUpdate==>'+subToUpdate);
            UPDATE subToUpdate;
        }
        resultMap.put('status', 'exist');
        return resultMap;
    }

    @AuraEnabled
    public static Map<String, String> uploadInvoiceCSV(String strfromlex) {
        Map<String, String> resultMap = new Map<String, String>();
        List<Contact> contactToInsert = new List<Contact>();
        Map<String, Id> parkingLocations = getParkingLocation();
        //system.debug(parkingLocations);
        Map<String, Parkit_Monthly_Subscription__c> existingSubs = new Map<String, Parkit_Monthly_Subscription__c>();
        List<Parkit_Monthly_Subscription__c> getSubscriptions = [SELECT Id, Parking_Location__c, Contact__r.Name, Contact__r.ParkIt_Id__c, Start_Date__c, End_Date__c, Payment_Method__c FROM Parkit_Monthly_Subscription__c];
        if(getSubscriptions.size()>0){
            for(Parkit_Monthly_Subscription__c sub: getSubscriptions){
                existingSubs.put(sub.Contact__r.ParkIt_Id__c, sub);
            }
        }
        Map<String, String> existingInvoice = new Map<String, String>();
        List<Parkit_Invoice__c> getInvoice = [SELECT Status__c, Invoice_Id__c FROM Parkit_Invoice__c];
        if(getInvoice.size()>0){
            for(Parkit_Invoice__c sub: getInvoice){
                existingInvoice.put(sub.Invoice_Id__c, sub.Status__c);
            }
        }
        List<Parkit_Invoice__c> invoiceToInsert = new List<Parkit_Invoice__c>();
        Map<String, Object> activeInvoiceData = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);
        for (String thiskey:activeInvoiceData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeInvoiceData.get(thiskey);
            String name = (String)getCSVData.get('name');
            String parkItNumber = getparkIt(name);
            //Check if same invoice and status exist then ignore
            if(parkItNumber != null){ //Email Exist
                Parkit_Monthly_Subscription__c subsData = existingSubs.get(parkItNumber);
                if(subsData != null){
                    Parkit_Invoice__c invoice = new Parkit_Invoice__c();
                    String csvParking = parkingLocations.get((String)getCSVData.get('address'));
                    String subsParking = subsData.Parking_Location__c;
                    String existingStatus = existingInvoice.get((String)getCSVData.get('invoiceId'));
                    String csvStatus = (String)getCSVData.get('status');
                    // Same parking for existing record in Subscription & the Parking of related record in csv. May be same user have multiple subs with diif parking. And no same status to insert, otherwise ignore
                    if(csvParking == subsParking && existingStatus != csvStatus){
                        //system.debug('invoiceId==>'+(String)getCSVData.get('invoiceId'));
                        //system.debug(existingStatus +'=='+csvStatus);
                        // system.debug('getCSVData==>'+getCSVData);
                        invoice.Parkit_Monthly_Subscription__c = subsData.Id;
                        invoice.Parking_Location__c = subsParking;
                        invoice.Status__c = (String)getCSVData.get('status');
                        invoice.Invoice_Id__c = (String)getCSVData.get('invoiceId');
                        invoice.Contact__c = subsData.Contact__c;
                        invoice.Total_Paid__c = currencyFormat((String)getCSVData.get('paid'));
                        invoice.Balance__c = currencyFormat((String)getCSVData.get('balance'));
                        invoice.Total_Due__c = currencyFormat((String)getCSVData.get('totalDue'));
                        invoice.Tax__c = currencyFormat((String)getCSVData.get('tax'));
                        invoice.Processing__c = currencyFormat((String)getCSVData.get('processing'));
                        invoice.Net__c = currencyFormat((String)getCSVData.get('net'));
                        invoice.Transaction_Type__c = transactionType((String)getCSVData.get('status'));
                        
                        String dateSent = (String)getCSVData.get('dateSent');
                        if(dateSent != null && dateSent != ''){
                            invoice.Invoice_Sent_Date__c = invoiceDateFormat(dateSent, 1);
                        } else {
                            invoice.Invoice_Sent_Date__c = null;
                            
                        }
                        String dateDue = (String)getCSVData.get('dateDue');
                        if(dateDue != null && dateDue != ''){
                            invoice.Invoice_Due_Date__c = invoiceDateFormat(dateDue, 0);
                        } 
                        else {
                            invoice.Invoice_Due_Date__c = null;
                        }
                        String datePaid = (String)getCSVData.get('datePaid');
                        if(datePaid != null && datePaid != ''){
                            invoice.Invoice_Paid_Date__c = invoiceDateFormat(datePaid, 0);
                        } else {
                            invoice.Invoice_Paid_Date__c = null;
                        }
                        invoiceToInsert.add(invoice);
                    }
                }
            }
        }
        if(invoiceToInsert.size()>0){
            INSERT invoiceToInsert;
            deleteDuplicateInvoice();

        }
        
        resultMap.put('status', 'exist');
        return resultMap;
    }
   
    /*** Delete Duplicate Invoice having status = Open */
    private static void deleteDuplicateInvoice(){
        List<AggregateResult> invoiceTotal = [SELECT Count(Id), Invoice_Id__c invoiceId FROM Parkit_Invoice__c GROUP BY Invoice_Id__c HAVING Count(Id) > 1];
        List<String> invoiceIds = new List<String>();
        for(AggregateResult invoice: invoiceTotal){
            invoiceIds.add((String)invoice.get('invoiceId'));
        }

        List<Parkit_Invoice__c> duplicateParkit = [SELECT Id, Status__c, Invoice_Id__c FROM Parkit_Invoice__c WHERE Invoice_Id__c IN: invoiceIds AND Status__c = 'Open'];
        List<Parkit_Invoice__c> invoiceToDelete = new List<Parkit_Invoice__c>();
        for(Parkit_Invoice__c parkit:duplicateParkit){
            invoiceToDelete.add(parkit);
        }
        if(invoiceToDelete.size()>0){
            DELETE invoiceToDelete;
        }
    }

    // Parking Location related to Olympia, to get Id using Name from CSV
    private static Map<String, Id> getParkingLocation(){
        Map<String, Id> parkingLocations = new Map<String, Id>();
        List<Site_Information__c> getParkingLocation = [SELECT Id, Alt_ParkIt_Name__c FROM Site_Information__c WHERE Tenant_Name__c = 'Olympia Parking'];
        for(Site_Information__c parking: getParkingLocation){
            parkingLocations.put(parking.Alt_ParkIt_Name__c, parking.Id);
        }
        return parkingLocations;
    }

    //Get All ParkIt Subscriptions
    private static Map<String, Id> getAllSubscriptions(){
        Map<String, Id> existingSubs = new Map<String, Id>();
        List<Parkit_Monthly_Subscription__c> getSubscriptions = [SELECT Id, Parking_Location__c, Contact__r.Name, Contact__r.ParkIt_Id__c, Start_Date__c, End_Date__c, Payment_Method__c FROM Parkit_Monthly_Subscription__c];
        if(getSubscriptions.size()>0){
            for(Parkit_Monthly_Subscription__c sub: getSubscriptions){
                existingSubs.put(sub.Contact__r.ParkIt_Id__c, sub.Id);
            }
        }
        return existingSubs;
    }

    //Get Parkit from Name
    private static String getparkIt(String name){
        return name.split(' ')[0];
    }

    //Get Proper Name
    private static Map<String, String> getName(String name){
        Map<String, String> resultMap = new Map<String, String>();
        List<String> splitName = name.split(' ', 2);
        List<String> remName = splitName[1].replaceAll('[^a-zA-Z0-9\\s+]', '').split(' ',2);
        // system.debug(remName[0]);
        String firstName = remName[0];
        String lastName = remName[0];
        if(remName.size() > 1){
            lastName = remName[1].trim();    
        }
        resultMap.put('firstName',firstName);
        resultMap.put('lastName',lastName);
        // system.debug(resultMap);
        return resultMap;
    }

    private static date dateFormat(String csvDate){
        //String d11 = '2020-05-06';
        List<String> splitDate = csvDate.split('-');
        String mergeDate = splitDate[0]+'-'+ splitDate[1] +'-'+ splitDate[2];
        system.debug(mergeDate);
        Date finalDate = date.valueOf(mergeDate);
        system.debug(finalDate);
        return finalDate;
    }

    private static Decimal currencyFormat(String val){
        // String removeDollar = val.replace('$', '').replace(',', '');
        String removeDollar = val.replaceAll('[^0-9.]', '');
        return decimal.valueOf(removeDollar);   
    }

    private static date invoiceDateFormat(String csvDate, Integer type){
        if(type == 1){
            csvDate= csvDate.split(' ')[0];
        }
        List<String> splitDate = csvDate.split('/');
        String mergeDate = splitDate[2]+'-'+ splitDate[0] +'-'+ splitDate[1];
        //system.debug(mergeDate);
        Date finalDate = date.valueOf(mergeDate);
        //system.debug(finalDate);
        return finalDate;
    }

    private static String transactionType(String status){
        String transType = '';
        List<String> stringSplit = status.split(' ');
        system.debug(stringSplit.size());
        if(stringSplit.size() > 1){
            if(stringSplit[1] == 'refunded'){
                transType = 'Refund';
            } else if(status == 'Partial Payment'){
                transType = 'Partial Payment';
            }
        } else {
            if(status == 'paid'){
                transType = 'Paid';
            } else if(status == 'Late'){
                transType = 'Late';
            } else if(status == 'Open'){
                transType = 'Open';
            }
            else if(status == 'void'){
                transType = 'Void';
            }
        }
        return transType;
    }

    // Get Olympia Parking Account Id
    // private static String getAccountId(){
    //     Account getAccount = [SELECT Id FROM Account WHERE Name = 'Olympia Parking Customer'];
    //     if(getAccount != null){
    //         return getAccount.Id;
    //     }
    //     return null;
    // }

    // Get Existing Contact List
    // private static Map<String, Contact> getAllContacts(){
    //     Map<String, Contact> existingContacts = new Map<String, Contact>();
    //     List<Contact> getContacts = [SELECT Id, ParkIt_Id__c, AccountId, Name, FirstName, LastName, Email, Type_of_Tenant_Data__c, Tenant_Name__c FROM Contact WHERE ParkIt_Id__c !=null];
    //     if(getContacts.size()>0){
    //         for(Contact contact: getContacts){
    //             existingContacts.put(contact.Email, contact);
    //         }
    //     }
    //     return existingContacts;
    // }

    // Get Existing Lead List
    // private static Map<String, Lead> getAllLeads(){
    //     Map<String, Lead> existingLeads = new Map<String, Lead>();
    //     List<Lead> getLeads = [SELECT id, FirstName, LastName, Name, Email, IsConverted FROM Lead];
    //     if(getLeads.size()>0){
    //         for(Lead lead: getLeads){
    //             existingLeads.put(lead.Email, lead);
    //         }
    //     }
    //     return existingLeads;
    // }
}

/** Insert all contact with Database.insert and
 *  get id and then insert subscription using that id.
 * For existing make a list and run seperate loop to create subscription*/
public with sharing class UploadFlashValetController {
    @AuraEnabled
    public static List<Site_Information__c> getLocationList(String locationName){
        system.debug('locationName==>'+locationName);
        Map<String, Object> accountListsData = (Map<String,Object>)JSON.deserializeUntyped(locationName);
        system.debug('accountListsData==>'+accountListsData);
        List<Object> objList = accountListsData.values();
        List<String> flexLocations = new List<String>();
        for (Object obj : objList) {
            flexLocations.add((String) obj); // Explicit cast
        }
        return [SELECT Id, Name FROM Site_Information__c WHERE Name IN: flexLocations];
    }

    /** Invoice First and Account Second  */ 

    /** Assign Dummy Contact to Invoice  */
    @AuraEnabled
    public static Map<String, String> uploadInvoiceCSV(String strfromlex) {
        Map<String, String> resultMap = new Map<String, String>();
        Map<String, Object> activeAccountData = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);

        /** Set Name and Email from CSV for Account & Contact*/
        List<String> accountNames = new List<String>();
        List<String> contEmails = new List<String>();
        List<Mobile_Transaction2__c> mobTransList = new List<Mobile_Transaction2__c>();
        String dummyContactId = getContactId();
        for (String thiskey:activeAccountData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)activeAccountData.get(thiskey);
            //system.debug('getCSVData==>'+getCSVData);
            Mobile_Transaction2__c mobTrans = new Mobile_Transaction2__c();
            mobTrans.Parking_Location__c = (String)getCSVData.get('location');
            mobTrans.Flash_Valet_Account__c = (String)getCSVData.get('accountNumber');
            mobTrans.Contact__c = dummyContactId;
            mobTrans.Event_Name__c = (String)getCSVData.get('event');
            mobTrans.Monthly__c = true;
            mobTrans.Status__c = (String)getCSVData.get('status');
            if(getCSVData.get('endDate') != '' && getCSVData.get('endDate') != null){
                mobTrans.End_Time__c = convertDateTime((String)getCSVData.get('endDate'));
            }
            mobTrans.Invoice_Amount__c = currencyFormat((String)getCSVData.get('total'));
            mobTrans.Name = invoiceRandomName();
            //mobTrans.Transaction_Date__c = System.today();
            mobTrans.Type_of_Tenant_Data__c = 'Parking';
            mobTrans.Tenant_Name__c = 'Bex Parking';
            if(getCSVData.get('invoiceDate') != '' && getCSVData.get('invoiceDate') != null){
                mobTrans.Start_Time__c = convertDateTime((String)getCSVData.get('invoiceDate'));
            }
            //system.debug('mobTrans==>'+mobTrans);
            system.debug((String)getCSVData.get('accountNumber')+'=='+(String)getCSVData.get('event')+'=='+(String)getCSVData.get('endDate')+'=='+(String)getCSVData.get('total')+'=='+(String)getCSVData.get('invoiceDate'));
            mobTransList.add(mobTrans);
        }
        if(mobTransList.size()>0){
            INSERT mobTransList;
            resultMap.put('status', 'success');
        } else {
            resultMap.put('status', 'exist');
        }
        return resultMap;
    }

    @AuraEnabled
    public static Map<String, String> uploadAccountCsv(String strfromlex){
        Map<String, String> resultMap = new Map<String, String>();
        Set<String> csvAccNumber = new Set<String>();
        Map<String, Map<String,String>> allCsvDatas = new Map<String, Map<String,String>>();
        Map<String, Object> accountListsData = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);
        // system.debug(accountListsData);

        /**Get All csv data in map to comapre Account# wiht Invoice */
        for (String thiskey:accountListsData.keySet()) {
            Map<String,Object> getCSVData = (Map<String,Object>)accountListsData.get(thiskey);
            //system.debug('getCSVData==>'+getCSVData);
            String accountNumber = (String)getCSVData.get('accNumber');
            Map<String,String> mergeData = new Map<String,String>();
            mergeData.put('email',(String)getCSVData.get('email'));
            mergeData.put('mobile',(String)getCSVData.get('mobile'));
            mergeData.put('contactName',(String)getCSVData.get('contactName'));
            mergeData.put('accountNumber',accountNumber);
            // system.debug('mergeData==>'+mergeData);
            allCsvDatas.put(accountNumber, mergeData);
            // system.debug(accountNumber+'==>'+allCsvDatas);       
        }
        //system.debug('allCsvDatas==>'+JSON.serialize(allCsvDatas));  
        //system.debug('keySet==>'+JSON.serialize(allCsvDatas.keySet()));  

        /*** Filter Account CSV and create Final List of existing Account# in Invoice**/
        List<String> contEmails = new List<String>();
        List<String> contMobile = new List<String>();
        List<String> contFlash = new List<String>();
        Map<String, Map<String,String>> finalCsvData = new Map<String, Map<String,String>>();
        List<AggregateResult> mobTrans = [SELECT Flash_Valet_Account__c flashNumber FROM Mobile_Transaction2__c WHERE Flash_Valet_Account__c IN: allCsvDatas.keySet() GROUP By Flash_Valet_Account__C];
        for(AggregateResult mob: mobTrans){
            Map<String,String> filterCsvData = allCsvDatas.get((String)mob.get('flashNumber'));
            String accountNumber = (String)filterCsvData.get('accountNumber');
            //system.debug('filterCsvData==>'+filterCsvData);
            if(filterCsvData.get('email') != ''){
                contEmails.add(filterCsvData.get('email'));
            }
            if(filterCsvData.get('mobile') != ''){
                contMobile.add(filterCsvData.get('mobile'));
            }
            if(accountNumber != ''){
                contFlash.add(accountNumber);
            }
            Map<String,String> finalRows = new Map<String,String>();
            finalRows.put('email',(String)filterCsvData.get('email'));
            finalRows.put('mobile',(String)filterCsvData.get('mobile'));
            finalRows.put('contactName',(String)filterCsvData.get('contactName'));
            finalRows.put('accountNumber',accountNumber);
            finalCsvData.put(accountNumber, finalRows); 
        }
        
        /** Fetch Contact existing with csv emails or mobile*/
        Map<String, Contact> existingEmailContacts = new Map<String, Contact>();
        Map<String, Contact> existingMobContacts = new Map<String, Contact>();
        Map<String, Contact> existingFlashContacts = new Map<String, Contact>();
        List<Contact> getContacts = [SELECT Id, Flash_Valet_Account__c, AccountId, Name, MobilePhone, FirstName, LastName, Email, Type_of_Tenant_Data__c, Tenant_Name__c FROM Contact WHERE Email IN: contEmails OR MobilePhone IN: contMobile OR Flash_Valet_Account__c IN: contFlash ];
        if(getContacts.size()>0){
            for(Contact contact: getContacts){
                if(contact.Email != '' && contact.Email != null){
                    existingEmailContacts.put(contact.Email, contact);
                }
                if(contact.MobilePhone != '' && contact.MobilePhone != null){
                    existingMobContacts.put(contact.MobilePhone, contact);
                }
                if(contact.Flash_Valet_Account__c != ''){
                    existingFlashContacts.put(contact.Flash_Valet_Account__c, contact);
                }
            }
        }
        System.debug('existingEmailContacts==>'+existingEmailContacts);
        System.debug('existingMobContacts==>'+existingMobContacts);
        System.debug('existingFlashContacts==>'+existingFlashContacts);
        system.debug('===========');
        
        /** List Name from Final csv data to create account if not exist  */
        Set<String> accountNames = new Set<String>();
        for (String key : finalCsvData.keySet()) {
            Map<String,String> uniqueRows = (Map<String,String>)finalCsvData.get(key);
            //if(uniqueRows.get('email') != ''){
                accountNames.add(uniqueRows.get('contactName'));
            //}
        }

        /** Get Existing Account having same Name */
        List<Account> accountLists = [SELECT Id, Name FROM Account WHERE Name IN: accountNames];
        Map<String, Id> existingAccounts = new Map<String, Id>();
        for(Account accList: accountLists){
            existingAccounts.put(accList.Name,accList.Id);
        }
        system.debug('existingAccounts==>'+existingAccounts);

        /** If account exist, fetch Id otherwise create new*/
        Set<Id> accountIds = new Set<Id>();
        List<Account> accToInsert = new List<Account>();
        String accRecordTypeId = getRecordTypeId('Account','Bex_Parking');
        for (String key : finalCsvData.keySet()) {
            Map<String,String> accountData = (Map<String,String>)finalCsvData.get(key);
            String name = (String)accountData.get('contactName');
            Map<String, String> fullName = getName(name);
            String accName = fullName.get('firstName')+' '+fullName.get('lastName');
            if(existingAccounts.containsKey(accName)){
                accountIds.add(existingAccounts.get(accname));
            }
            else {
                Account accInsert = new Account();
                accInsert.Name = accName;
                accInsert.RecordTypeId = accRecordTypeId;
                accInsert.Tenant_Name__c='Bex Parking';
                accInsert.Type_of_Tenant_Data__c='Parking';
                accInsert.Bex_Parking__c = true;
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

        /*** Get All Accounts created from csv or existing with same name */
        List<Account> accountListsAfterInsert = [SELECT Id, Name FROM Account WHERE Id IN: accountIds];
        Map<String, Id> accountForContact = new Map<String, Id>();
        for(Account accList: accountListsAfterInsert){
            accountForContact.put(accList.Name,accList.Id);
        }

        /** Compare email & mobile to check existing contact or create new if not
         * Also, update check Flash(Account#) on that contact if blank
         */
        String conRecordTypeId = getRecordTypeId('Contact','Bex_Parking');
        List<Contact> contactToUpsert = new List<Contact>();
        Set<Id> contactIds = new Set<Id>();
        Set<String> conExist = new Set<String>();
        Map<String, String> multiAccountCont = new Map<String, String>();
        for (String key : finalCsvData.keySet()) {
            Map<String,String> contactData = (Map<String,String>)finalCsvData.get(key);
            //system.debug('contactData==>'+contactData);
            String email = (contactData.get('email')).toLowerCase();
            String mobile = (contactData.get('mobile')).toLowerCase();
            String accountNumber = (contactData.get('accountNumber'));
            //system.debug('email==>'+email);
            String name = (String)contactData.get('contactName');
            Contact conData = new Contact();
            Contact checkEmailExist = existingEmailContacts.get(email);
            Contact checkPhoneExist = existingMobContacts.get(mobile);
            Contact checkFlashExist = existingFlashContacts.get(accountNumber);
            system.debug('checkFlashExist==>'+checkFlashExist);
            if(checkEmailExist != null || checkPhoneExist != null || checkFlashExist != null){
                if(checkFlashExist != null && accountNumber != ''){
                    if(checkFlashExist.Flash_Valet_Account__c != null){
                        contactIds.add(checkFlashExist.Id);
                    } else {
                        conData.Id = checkFlashExist.Id;
                        conData.Flash_Valet_Account__c = accountNumber;
                        contactToUpsert.add(conData);
                    }
                }
                else if(checkEmailExist != null && email != ''){
                    if(checkEmailExist.Flash_Valet_Account__c != null){
                        contactIds.add(checkEmailExist.Id);
                    } else {
                        conData.Id = checkEmailExist.Id;
                        conData.Flash_Valet_Account__c = accountNumber;
                        contactToUpsert.add(conData);
                    }
                }
                else if(checkPhoneExist != null && mobile != ''){
                    if(checkPhoneExist.Flash_Valet_Account__c != null){
                        contactIds.add(checkPhoneExist.Id);
                    } else {
                        conData.Id = checkPhoneExist.Id;
                        conData.Flash_Valet_Account__c = accountNumber;
                        contactToUpsert.add(conData);
                    }
                }
            } else {
                /**Allow to create contact with blank email also. But check no duplicate emails */
                if(!conExist.contains(email)){
                    Map<String, String> fullName = getName(name);
                    conData.RecordTypeId = conRecordTypeId;
                    conData.FirstName = fullName.get('firstName');
                    conData.LastName = fullName.get('lastName');
                    //conData.AccountId = accountForContact.get(fullName.get('firstName')+' '+fullName.get('lastName'));
                    conData.Email = email;
                    conData.MobilePhone = mobile;
                    conData.Flash_Valet_Account__c = accountNumber;
                    conData.Type_of_Tenant_Data__c = 'Parking';
                    conData.Tenant_Name__c = 'Bex Parking';
                    conData.Bex_Parking__c = true;
                    if(email == null || email == ''){
                        conData.Dont_Sync_to_MC__c = true;
                    }
                    contactToUpsert.add(conData);
                    system.debug('contactToUpsert==>'+contactToUpsert);
                    if(email != ''){
                        conExist.add(email);
                    }
                } else {
                    /*** Add emails having mutiple different account# in csv but not saved in Contact Flash field.
                     *  Account# in key side otherwise. If we use email then overwrite all and show last element. 
                      */
                    multiAccountCont.put(accountNumber, email);
                }
            }
        }
        //system.debug(JSON.serialize(contactToUpsert));
        if(contactToUpsert.size() > 0){
            Database.upsertResult[] srList = Database.upsert(contactToUpsert, false);
            for(Database.upsertResult sr : srList){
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
        system.debug('contactIds==>'+contactIds);

        /*** Get Flash Valet Id of Contacts to update it On Mobile Transaction */
        Map<String, String> flashAccounts  = new Map<String, String>();
        List<Contact> getFlashContacts = [SELECT Id, Flash_Valet_Account__c FROM Contact WHERE Id IN: contactIds];
        if(getFlashContacts.size()>0){
            for(Contact contact: getFlashContacts){
                flashAccounts.put(contact.Flash_Valet_Account__c,contact.Id);
            }
        }

        /*** Get Contact Id of Flash Valet Id, not exist in Contacts Flash field but use existing email*/
        Set<String> uniqueContactEmails = new Set<String>(multiAccountCont.values());
        List<Contact> getNoFlashContacts = [SELECT Id, Flash_Valet_Account__c, Email FROM Contact WHERE Email IN: uniqueContactEmails];
        Map<String, String> noFlashContacts = new Map<String, String>();
        if(getNoFlashContacts.size()>0){
            for(Contact contact: getNoFlashContacts){
                noFlashContacts.put(contact.Email, contact.Id);
            }
        }
        for (String accNumKey : multiAccountCont.keySet()) {
            String accNumEmail = multiAccountCont.get(accNumKey);
            if(noFlashContacts.containsKey(accNumEmail)){
                flashAccounts.put(accNumKey,noFlashContacts.get(accNumEmail));
            }
        }

 
        /** Update dummy Contact to original contact Id on Mobile Transaction  */
        String dummyContactId = getContactId();
        List<Mobile_Transaction2__c> updateMobTrans = new List<Mobile_Transaction2__c>();
        List<Mobile_Transaction2__c> dummyMobTrans = [SELECT Id, Contact__c, Flash_Valet_Account__c FROM Mobile_Transaction2__c WHERE Contact__c =: dummyContactId AND Flash_Valet_Account__c IN: flashAccounts.keySet()];
        for(Mobile_Transaction2__c mob: dummyMobTrans){
            if(flashAccounts.containsKey(mob.Flash_Valet_Account__c)){
                mob.Contact__c = flashAccounts.get(mob.Flash_Valet_Account__c);
                updateMobTrans.add(mob);
            }
        }

         
        if(updateMobTrans.size()>0){
            UPDATE updateMobTrans;
        }
        resultMap.put('status', 'exist');
        return resultMap;
    }

    //Get dummy contact id(BEXFLashAccount) to assign Mobile Transaction
    private static String getContactId(){
        String contId = '';
        List<Contact> conList = [SELECT Id FROM Contact WHERE Name = 'Parker BEXFLashAccount'];
        if(conList.size()>0){
            contId = conList[0].Id;
        }
        return contId;
    }

    private static DateTime convertDateTime(String csvDate){
        List<String> inputDate = csvDate.split(' ');
        Integer day = Integer.valueOf(inputDate[0]);

        // Create a map of month abbreviations to month numbers.
        Map<String, Integer> monthMap = new Map<String, Integer>{
            'Jan' => 1, 'Feb' => 2, 'Mar' => 3, 'Apr' => 4,
            'May' => 5, 'Jun' => 6, 'Jul' => 7, 'Aug' => 8,
            'Sep' => 9, 'Oct' => 10, 'Nov' => 11, 'Dec' => 12
        };
        Integer month = monthMap.get(inputDate[1]);
        Integer year = Integer.valueOf(inputDate[2]);
        Date parsedDate = Date.newInstance(year, month, day);
        DateTime dt = DateTime.newInstance(parsedDate, Time.newInstance(0, 0, 0, 0));
        String formattedDateTime = dt.format('yyyy-MM-dd');
        String timestamp = formattedDateTime+'T7:00:00.000+0000';
        return (DateTime)Json.deserialize('"'+timestamp+'"', DateTime.class);        
    }

    /** generateRandomNumber and append FLAfor Invoice Name */
    private static string invoiceRandomName(){
        Integer min = 100000;
        Integer max = 999999;
        // Generate a random integer between min and max (inclusive)
        Integer randomNumber = Math.round(Math.random() * (max - min)) + min;
        //System.debug('Random Number: ' + randomNumber);
        return 'FLA'+randomNumber;
    }

    /*** Get Record Type Id */
    private static String getRecordTypeId(String objectName, String devName){
        String recordTypeId = '';
        List<RecordType> getRecordType = [SELECT Id, Name, DeveloperName FROM RecordType WHERE SObjectType =:objectName AND DeveloperName =: devName];
        if(getRecordType.size()>0){
            recordTypeId = getRecordType[0].Id;
        }
        return recordTypeId;
    }

     //Get Proper Name
     private static Map<String, String> getName(String name){
        Map<String, String> resultMap = new Map<String, String>();
        List<String> remName = name.split(' ',2);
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

    private static Decimal currencyFormat(String val){
        // String removeDollar = val.replace('$', '').replace(',', '');
        String removeDollar = val.replaceAll('[^0-9.]', '');
        return decimal.valueOf(removeDollar);   
    }

}
global class MergeAndRemoveDuplicateContactBatch implements Database.Batchable<sObject>, Database.Stateful{
    global Iterable<SObject> start(Database.BatchableContext BC){

        List<AggregateResult> results = [
            SELECT Count(Id), Email FROM Contact WHERE Email != null Group By Email HAVING Count(Id) > 1
        ];
        return (Iterable<SObject>)results;
    }

    global void execute(Database.BatchableContext BC, List<AggregateResult> conData){
        Set<String> conEmails = new Set<String>();
        for(AggregateResult agg: conData){
            conEmails.add((String)agg.get('Email')); 
        }

        //Use that contact Id as Main which are used as Converted Contact Id 
        List<String> convertedContactIds = new List<String>();
        List<String> convertedContactEmails = new List<String>();
        List<Lead> leadData = [SELECT Id, ConvertedContact.Email, ConvertedContactId  FROM Lead WHERE isConverted = true AND ConvertedContact.Email IN: conEmails];
        for(Lead lead:leadData){
            if(!convertedContactIds.contains(lead.ConvertedContact.Email)){
                convertedContactIds.add(lead.ConvertedContactId);
                convertedContactEmails.add(lead.ConvertedContact.Email);                
            }
        }

        Set<String> emailExist = new Set<String>();
        List<String> duplicateContactIds = new List<String>();
        Map<String, String> parentContactId = new Map<String, String>();
        Map<String, Contact> parentRecords = new Map<String, Contact>();
        Map<String, List<Contact>> duplicateRecords = new Map<String, List<Contact>>();
        List<Contact> conDetail = [SELECT Id, Name, Email, Phone, MobilePhone, Normalised_Phone__c, Normalised_MobilePhone__c, ParkIt_Id__c FROM Contact WHERE Email IN: conEmails ORDER By CreatedDate ASC];
        for(Contact con:conDetail){
            List<Contact> dupCon = new List<Contact>();
            if(convertedContactEmails.contains(con.Email)){
                if(convertedContactIds.contains(con.Id)){
                    parentContactId.put(con.Email, con.Id);
                    parentRecords.put(con.Email, con);
                } else {
                    duplicateContactIds.add(con.Id);
                    if(duplicateRecords.containsKey(con.Email)){
                        dupCon = duplicateRecords.get(con.Email);
                        dupCon.add(con);
                    } else {
                        dupCon.add(con);
                    }
                    duplicateRecords.put(con.Email, dupCon);
                }
            } 
            else {
                if(emailExist.contains(con.Email)){
                    duplicateContactIds.add(con.Id);
                    if(duplicateRecords.containsKey(con.Email)){
                        dupCon = duplicateRecords.get(con.Email);
                        dupCon.add(con);
                    } else {
                        dupCon.add(con);
                    }
                    duplicateRecords.put(con.Email, dupCon);
                } else {
                    emailExist.add(con.Email);
                    parentContactId.put(con.Email, con.Id);
                    parentRecords.put(con.Email, con);
                }     
            }       
        }

        system.debug('###duplicateContactIds==>'+duplicateContactIds);
        system.debug('####parentContactId==>'+parentContactId);


        //Check Child Objects and update Contact Id of Main Contact
        List<Mobile_Transaction2__c> mobTransactions = [SELECT Id, Contact__c, Contact__r.Email, Contact__r.Name FROM Mobile_Transaction2__c WHERE Contact__c IN: duplicateContactIds];
        if(mobTransactions.size()>0){
            for(Mobile_Transaction2__c mobTrans: mobTransactions){
                system.debug('###mobTransactions==>'+mobTrans.Contact__c +'=='+mobTrans.Contact__r.Email);
                mobTrans.Contact__c = parentContactId.get(mobTrans.Contact__r.Email);
            }
            UPDATE mobTransactions;
        }
        
        /* Only allowed Zocola Contacts
        List<QRForm__c> qrForms = [SELECT Id, Contact__c, Contact__r.Email FROM QRForm__c WHERE Contact__c IN: duplicateContactIds];
        if(qrForms.size()>0){
            for(QRForm__c form: qrForms){
                system.debug('###qrForms==>'+form.Contact__r.Email);
                form.Contact__c = parentContactId.get(form.Contact__r.Email);
            }
            UPDATE qrForms;
        }
       
        List<Reservation__c> reservations = [SELECT Id, Contact__c, Contact__r.Email FROM Reservation__c WHERE Contact__c IN: duplicateContactIds];
        if(qrForms.size()>0){
            for(Reservation__c res: reservations){
                system.debug('###Reservation==>'+res.Contact__r.Email);
                res.Contact__c = parentContactId.get(res.Contact__r.Email);
            }
            UPDATE reservations;
        }*/

        List<et4ae5__IndividualEmailResult__c> individualResult = [SELECT Id, et4ae5__Contact__c, et4ae5__Contact__r.Email FROM et4ae5__IndividualEmailResult__c WHERE et4ae5__Contact__c IN: duplicateContactIds];
        if(individualResult.size()>0){
            for(et4ae5__IndividualEmailResult__c res: individualResult){
                system.debug('###Individual Result==>'+res.et4ae5__Contact__r.Email);
                res.et4ae5__Contact__c = parentContactId.get(res.et4ae5__Contact__r.Email);
            }
            UPDATE individualResult;
        }

        List<Form__c> forms = [SELECT Id, Contact__c, Contact__r.Email FROM Form__c WHERE Contact__c IN: duplicateContactIds];
        if(forms.size()>0){
            for(Form__c res: forms){
                system.debug('###Forms__c==>'+res.Contact__r.Email);
                res.Contact__c = parentContactId.get(res.Contact__r.Email);
            }
            UPDATE forms;
        }

        List<Parking_Monthly_Subscription__c> montSubs = [SELECT Id, Contact__c, Contact__r.Email FROM Parking_Monthly_Subscription__c WHERE Contact__c IN: duplicateContactIds];
        if(montSubs.size()>0){
            for(Parking_Monthly_Subscription__c subs: montSubs){
                system.debug('###Monthly Subs==>'+subs.Contact__r.Email);
                subs.Contact__c = parentContactId.get(subs.Contact__r.Email);
            }
            UPDATE montSubs;
        }

        system.debug('###duplicateRecords==>'+duplicateRecords);
        system.debug('####parentRecords==>'+parentRecords);

        // Copy Fields from Duplicate to Main Contact
        List<Contact> conToUpdate = new List<Contact>();
        Set<String> finalCont = parentRecords.keySet();
        for(String finalC: finalCont){
            Contact parentContact = parentRecords.get(finalC);
            List<Contact> duplicateContacts = duplicateRecords.get(finalC);
            system.debug('###finalContact==>'+parentContact);
            system.debug('###duplicateContacts==>'+duplicateContacts);
            Boolean isPhoneSelected = false;
            Boolean isMobileSelected = false;
            Boolean isParkItSelected = false;
            for(Contact dup: duplicateContacts){
                if(parentContact.Normalised_Phone__c == null && dup.Normalised_Phone__c != null && !isPhoneSelected){
                    parentContact.Phone = dup.Normalised_Phone__c;
                    isPhoneSelected = true;
                }
                if(parentContact.Normalised_MobilePhone__c == null && dup.Normalised_MobilePhone__c != null && !isMobileSelected){
                    parentContact.MobilePhone = dup.Normalised_Phone__c;
                    isMobileSelected = true;
                }
                if(parentContact.ParkIt_Id__c == null && dup.ParkIt_Id__c != null && !isParkItSelected){
                    parentContact.ParkIt_Id__c = dup.ParkIt_Id__c;
                    isParkItSelected = true;
                }
                conToUpdate.add(dup);
            }
        }
        system.debug('###conToUpdate==>'+conToUpdate);
        Database.upsertResult[] srList = Database.upsert(conToUpdate, false);
        for(Database.upsertResult sr : srList){
            if (sr.isSuccess()) {
                system.debug('###conToUpdate sr==>'+sr);
            }
            else {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('The following error has occurred.');                    
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Update Contact fields: ' + err.getFields());
                }
            }     
        } 

        // DELETE Duplicate Contacts
        List<Contact> deleteCont = [SELECT Id, Description FROM Contact WHERE Id IN: duplicateContactIds];
        Database.DeleteResult[] results = Database.delete(deleteCont, false);
        for (Integer i = 0; i < results.size(); i++) {
            if (results[i].isSuccess()) {
                System.debug('###Deleted Contacts: ' + deleteCont[i].Id);
            } else {
                for (Database.Error err : results[i].getErrors()) {
                    System.debug('Failed to delete ' + deleteCont[i].Id + ': ' + err.getMessage());
                }
            }
        }
    }

    global void finish(Database.BatchableContext BC){
        system.debug('###MergeAndRemoveDuplicateContactBatch Done');
    }
}
/* RUN
    MergeAndRemoveDuplicateContactBatch be = new MergeAndRemoveDuplicateContactBatch();
    database.executeBatch(be);
*/
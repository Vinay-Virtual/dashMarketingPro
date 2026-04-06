public class UpdateCheckBoxAfterConversionHandler {
    public static void updateCheckBoxes(List<Lead> leadDetails) {
        system.debug('###leadDetails==>'+leadDetails);
        Map<Id, String> contactIdToTenantMap = new Map<Id, String>();
        Map<Id, String> accountToTenantMap = new Map<Id, String>();
        for (Lead ld : leadDetails) {
            if (ld.IsConverted && ld.ConvertedContactId != null && ld.Tenant_Name__c != null) {
                contactIdToTenantMap.put(ld.ConvertedContactId, ld.Tenant_Name__c);
                accountToTenantMap.put(ld.ConvertedAccountId, ld.Tenant_Name__c);
            }
        }
        system.debug('###contactIdToTenantMap==>'+contactIdToTenantMap);
        system.debug('###accountToTenantMap==>'+accountToTenantMap);

        //Update Converted Contact CheckBox as per the Lead Tenant
        if (!contactIdToTenantMap.isEmpty()) {
            List<Contact> updatedContacts = new List<Contact>();
            for (Contact con : [
                SELECT Id, Power_Parking__c, Olympia_Parking__c, BEX_Parking__c, OVG__c, Interstate_Parking__c, Legacy_Parking__c, Select_Garages__c, Park1_Chicago__c, ParkX__c, Riverside__c, Denison__c, Millennium_Garages__c
                FROM Contact
                WHERE Id IN :contactIdToTenantMap.keySet()]) 
            {
                String leadTenant = contactIdToTenantMap.get(con.Id);
                String tenantCheckBox = 'OVG__c'; //CheckBox Name is not same as Tenant Value
                if(leadTenant != 'OVG Entertainment'){
                    tenantCheckBox = leadTenant.replace(' ','_')+'__c';
                }
                if(!(Boolean)con.get(tenantCheckBox)) {
                    con.put(tenantCheckBox, true);
                    updatedContacts.add(con);
                }
            }
            system.debug('updatedContacts==>'+updatedContacts);
            if (!updatedContacts.isEmpty()) {
                update updatedContacts;
            }
        }

        //Update Converted Account CheckBox as per the Lead Tenant
        if (!accountToTenantMap.isEmpty()) {
            List<Account> updatedAccounts = new List<Account>();
            for (Account con : [
                SELECT Id, Power_Parking__c, Olympia_Parking__c, BEX_Parking__c, OVG__c, Interstate_Parking__c, Legacy_Parking__c, Select_Garages__c, Park1_Chicago__c, ParkX__c, Riverside__c, Denison__c, Millennium_Garages__c
                FROM Account
                WHERE Id IN :accountToTenantMap.keySet()]) 
            {
                String leadTenant = accountToTenantMap.get(con.Id);
                String tenantCheckBox = 'OVG__c'; //CheckBox Name is not same as Tenant Value
                if(leadTenant != 'OVG Entertainment'){
                    tenantCheckBox = leadTenant.replace(' ','_')+'__c';
                }
                if(!(Boolean)con.get(tenantCheckBox)) {
                    con.put(tenantCheckBox, true);
                    updatedAccounts.add(con);
                }
            }
            system.debug('###updatedAccounts==>'+updatedAccounts);
            if (!updatedAccounts.isEmpty()) {
                update updatedAccounts;
            }
        }
    }
}
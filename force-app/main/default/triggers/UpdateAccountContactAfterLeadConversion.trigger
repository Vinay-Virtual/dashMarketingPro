/** Update Account & Contact Record Type and checked checkbox as per the Lead Tenant for related account and contact  */
trigger UpdateAccountContactAfterLeadConversion on Lead (after update) {
    String tenantName = '';
    String tenantVal = '';
    String convertedAccountId = '';
    String ConvertedContactId = '';
    for(Lead leadData : Trigger.new){
        if(leadData.IsConverted == true && leadData.Tenant_Name__c != '' && leadData.Tenant_Name__c != null){
            tenantName = leadData.Tenant_Name__c;
            tenantVal = tenantName.replace(' ','_')+'__c';
            convertedAccountId = leadData.ConvertedAccountId;
            ConvertedContactId = leadData.ConvertedContactId;
        }
    }
    if(tenantVal != ''){
        RecordType accountRecordId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE SobjectType  = 'Account' AND Name =:tenantName  ];
        system.debug('accountRecordId==>'+accountRecordId.Id);

        RecordType contactRecordId = [SELECT Id, Name, DeveloperName FROM RecordType WHERE SobjectType  = 'Contact' AND Name =:tenantName  ];
        system.debug('contactRecordId==>'+contactRecordId.Id);

        String soqlQuery = 'SELECT Id, Name, RecordTypeId, RecordType.Name, '+ tenantVal +' FROM Account WHERE Id = :convertedAccountId';
        List<Account> accData = Database.query(soqlQuery);
        for(Account acc: accData){
            system.debug(acc.RecordType.Name);
            system.debug(tenantVal);
            if(acc.RecordType.Name != tenantName){
                acc.RecordTypeId = accountRecordId.Id;
            }
            if(acc.get(tenantVal) != true){
                acc.put(tenantVal, true);
            }
        }
        //system.debug('accData==>'+accData);
        UPDATE accData;

        String csoqlQuery = 'SELECT Id, Name, RecordTypeId, RecordType.Name, '+ tenantVal +' FROM Contact WHERE Id = :ConvertedContactId';
        List<Contact> conData = Database.query(csoqlQuery);
        for(Contact con: conData){
            if(con.RecordType.Name != tenantName){
                con.RecordTypeId = contactRecordId.Id;
            }
            if(con.get(tenantVal) != true){
                con.put(tenantVal, true);
            }
        }
        //system.debug('conData==>'+conData);
        UPDATE conData;
    }
}
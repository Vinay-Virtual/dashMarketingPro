global class UpdateIndividualEmailTenantBatch implements Database.Batchable<SObject> {
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, et4ae5__FromName__c, Tenant_Name__c FROM et4ae5__IndividualEmailResult__c WHERE Tenant_Name__c = null';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<et4ae5__IndividualEmailResult__c> emailResults){
        List<String> tenantNames = getLeadPicklistValues('Lead', 'Tenant_Name__c');
        for(et4ae5__IndividualEmailResult__c trig:emailResults){
            //system.debug(trig.et4ae5__FromName__c);
            String nameInitial = trig.et4ae5__FromName__c.substring(0, 3);
            //System.debug(nameInitial);
            for(String tenant: tenantNames){
                if(tenant.toLowerCase().contains(nameInitial.toLowerCase())){
                    trig.Tenant_Name__c = tenant;
                    system.debug(nameInitial+'<==>'+tenant);
                }
            }
        }
        UPDATE emailResults;
    }
    global void finish(Database.BatchableContext BC){
        system.debug('Lead converted successfully!');  
    }

    public static List<String> getLeadPicklistValues(String parentObject, String fieldName){
        List<String> values = new List<String>();
        List<Schema.DescribeSobjectResult> results = Schema.describeSObjects(new List<String>{parentObject});
        for(Schema.DescribeSobjectResult res : results) {
            for (Schema.PicklistEntry entry : res.fields.getMap().get(fieldName).getDescribe().getPicklistValues()) 
            {
                if (entry.isActive()) {
                    values.add(entry.getLabel());
                }
            }
        }
        return values;
    }
}
/* RUN
    UpdateIndividualEmailTenantBatch be = new UpdateIndividualEmailTenantBatch();
    database.executeBatch(be);
*/
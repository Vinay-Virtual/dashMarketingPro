public class UpdateTenantTriggerHandlerController {
    public static void updateTenantTriggerSend(List<et4ae5__Automated_Send__c> triggerSend){
        List<String> tenantNames = getLeadPicklistValues('Lead', 'Tenant_Name__c');
        for(et4ae5__Automated_Send__c trig:triggerSend){
            if(trig.et4ae5__FromName__c != null){
                String nameInitial = trig.et4ae5__FromName__c.substring(0, 3);
                for(String tenant: tenantNames){
                    if(tenant.toLowerCase().contains(nameInitial.toLowerCase())){
                        trig.Tenant_Name__c = tenant;
                    }
                }
            }
        }
    }

    public static void updateTenantIndivialResult(List<et4ae5__IndividualEmailResult__c> emailResult){
        List<String> tenantNames = getLeadPicklistValues('Lead', 'Tenant_Name__c');
        for(et4ae5__IndividualEmailResult__c email:emailResult){
            if(email.et4ae5__FromName__c != null){
                String nameInitial = email.et4ae5__FromName__c.substring(0, 3);
                for(String tenant: tenantNames){
                    if(tenant.toLowerCase().contains(nameInitial.toLowerCase())){
                        email.Tenant_Name__c = tenant;
                    }
                }
            }
        }
    }

    private static List<String> getLeadPicklistValues(String parentObject, String fieldName){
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
({
    init : function(component, event, helper) {
        helper.getTenantName(component);
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        if(component.get("v.accountId") != ''){
            component.set('v.showSpinner',true);
            const fields = event.getParam('fields');
            fields.RecordTypeId = component.get("v.selectedRecordType");
            fields.Type_of_Tenant_Data__c = 'Parking';
            fields.Tenant_Name__c = component.get("v.tenantName");
            fields.Status ='New';
            console.log(fields)
            component.find('recordEditFormId').submit(fields);
        }
        else {
            component.find('notifLib').showToast({
                "title": 'Select Account Id for this Contact to create and convert lead.',
                "variant": "error"
            });
        }
    },
    handleSuccess: function(component, event, helper){
        var record = event.getParam("response");
        // console.log(record)
        var apiName = record.apiName;
        var myRecordId = record.id;
        console.log(apiName +'==='+myRecordId)
        console.log(component.get("v.accountId"));
        var action = component.get("c.convertLead");
        action.setParams({
            contactId: component.get("v.recordId"),
            accountId: component.get("v.accountId"),
            leadId: record.id
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                console.log(result);
                if(result.status == 'success'){
                    component.find('notifLib').showToast({
                        "title": result.message,
                        "variant": "success"
                    });
                    window.location.reload() 
                } else {
                    component.set('v.showSpinner',false);
                    component.find('notifLib').showToast({
                        "title": result.message,
                        "variant": "error"
                    });
                }
            }          
        });
        $A.enqueueAction(action);
    }
})
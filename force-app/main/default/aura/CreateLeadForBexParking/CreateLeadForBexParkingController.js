({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component);
    },
    addLead : function(component, event, helper) {
        component.set('v.isOpen',true);
    },
    cancel: function(component, event, helper){
        component.set('v.isOpen',false);
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        component.set('v.showSpinner',true);
        var location = component.find("location").get("v.value")
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.recordTypeId");
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        fields.Status ='New';
        if(location != 'all'){
            fields.Parking_Location__c = location;
        }
        console.log(fields)
        component.find('recordEditFormId').submit(fields);
    },
    handleSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Lead created successfully!",
            "variant": "success"
        });
        window.location.reload()    
    },
    handleError: function(component, event, helper){ 
        component.set('v.showSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        if(errorMessage == 'Use one of these records?'){
            component.find('notifLib').showToast({
                "title": "Duplicate record detected!",
                "variant": "error"
            });
        }
    }
})
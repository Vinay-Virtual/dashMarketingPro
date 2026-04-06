({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,'Site_Information__c');
    },
    
    addLocation : function(component, event, helper) {
        //component.set('v.isLocOpen',true);
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/lightning/n/Create_Parking_Location"  // Replace with the custom URL or relative path
        });
        urlEvent.fire();
    },
    cancelLoc: function(component, event, helper){
        component.set('v.isLocOpen',false);
    },
    handleLocSubmit: function(component, event, helper){
        event.preventDefault();
        component.set('v.showLocSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.locRecordTypeId");
        fields.Stage__c = 'Active Contract';
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        // console.log(fields)
        component.find('locRecordEditFormId').submit(fields); 
    },
    handleLocSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Parking Location created successfully!",
            "variant": "success"
        });
        window.location.reload()
    }, 
    handleLocError: function(component, event, helper){ 
        component.set('v.showLocSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        // if(errorMessage == 'Use one of these records?'){
        //     component.find('notifLib').showToast({
        //         "title": "Duplicate record detected!",
        //         "variant": "error"
        //     });
        // }
    },
})
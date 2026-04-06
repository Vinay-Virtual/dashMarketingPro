({
    init : function(component, event, helper) {
        helper.getVenues(component);
        helper.getRecordType(component);
    },
    addLead : function(component, event, helper) {
        component.set('v.isOpen',true);
    },
    cancel: function(component, event, helper){
        component.set('v.isOpen',false);
    },
    onChangeVenue:  function(component, event, helper){
        var selectedVenue = component.find('venue').get("v.value");
        helper.getParkingLocations(component,selectedVenue);
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        var isError = false;
        var message = '';
        var venue = component.find("venue").get("v.value")
        if(venue == 'none'){
            isError = true;
            message = 'Select Venue';
            
        } else {
            var location = component.find("park_location").get("v.value")
            if(location == 'none'){
                isError = true;
                message = 'Select Parking Location';
            }
        }
        if(!isError){
            component.set('v.showSpinner',true);
            const fields = event.getParam('fields');
            console.log(fields)
            fields.RecordTypeId = component.get("v.recordTypeId");
            fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
            fields.Tenant_Name__c = component.get("v.tenantName");
            fields.Status ='New';
            fields.Venue__c = venue;
            fields.Parking_Location__c = location;
            component.find('recordEditFormId').submit(fields);
        } else {
            component.set('v.showSpinner',false);
            component.find('notifLib').showToast({
                "title": message,
                "variant": "error"
            });
        }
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
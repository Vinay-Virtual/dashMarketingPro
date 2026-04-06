({
    init : function(component, event, helper) {
        helper.getContactDetails(component,'load');
    },
    editContact : function(component, event, helper) {
        component.set('v.isOpen',true);
        component.set('v.showSpinner',false);
    },
    cancel: function(component, event, helper){
        component.set('v.isOpen',false);
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        component.set('v.showSpinner',true);
        const fields = event.getParam('fields');
        component.find('recordEditFormId').submit(fields);
    },
    handleSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Contact updated successfully!",
            "variant": "success"
        });
        //window.location.reload()    
        helper.getContactDetails(component,'update');
    },
    handleError: function(component, event, helper){ 
        component.set('v.showSpinner',false);
        var errorMessage = event.getParam("detail");
        //console.log("Error Message : " + errorMessage);
        component.find('notifLib').showToast({
            "title": "Something went wrong!",
            "variant": "error"
        });
    }
})
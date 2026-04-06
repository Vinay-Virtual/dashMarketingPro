({
    init : function(component, event, helper) {
        // alert(component.get("v.recordId"));
        // component.find('notifLib').showToast({
        //     "title": "Email sent successfully!",
        //     "variant": "success"
        // });
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        const fields = event.getParam('fields');
        fields.Contact__c = component.get("v.recordId");
        component.find('recordEditFormId').submit(fields);
    },
    handleSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Subscription added successfully!",
            "variant": "success"
        });
        var recordId = component.get("v.recordId");
        var editPageUrl = '/lightning/r/Contact/'+recordId+'/view'; 
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": editPageUrl
        });
        urlEvent.fire();
        
        
    }
})
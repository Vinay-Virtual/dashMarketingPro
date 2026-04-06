({
    myAction : function(component, event, helper) {

    },
    closeAddProductPopup: function(component, event, helper){ 
        // component.set("v.isPopupOpen", false)
        var editPageUrl = '/lightning/o/Monthly_Subscription_Component__c/list';
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": editPageUrl
        });
        urlEvent.fire();
    }
})
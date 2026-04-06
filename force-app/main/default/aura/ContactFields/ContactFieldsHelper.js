({
    getContactDetails : function(component,type) {
        var recordId = component.get("v.recordId");
        var action = component.get("c.getTransactionData");
        action.setParams({
            "contId" : recordId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.contactFields", response.getReturnValue());
               if(type=='update'){
                    component.set('v.showSpinner',false);
                    component.set("v.isOpen",false);
                }
            }
        });
        $A.enqueueAction(action);
    }
})
({
    init1 : function(component, event, helper) {
        var recordId = component.get("v.recordId");
        var action = component.get("c.checkContactExist");
        action.setParams({
            "leadId" : recordId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('Testinh')
                console.log('===='+response.getReturnValue())
                component.set("v.contactExist", response.getReturnValue());
            } else {
                // alert("Failed with state: " + state);
            }
        });
        $A.enqueueAction(action);
    }   
})
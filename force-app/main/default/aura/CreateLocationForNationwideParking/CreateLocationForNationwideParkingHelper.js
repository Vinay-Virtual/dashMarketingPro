({
    getRecordTypeId : function(component, objectApiName) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: objectApiName,
            devName: component.get("v.recordType")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                if(objectApiName == 'Site_Information__c'){
                    component.set("v.locRecordTypeId", response.getReturnValue());    
                }
            }
        });
        $A.enqueueAction(action);
    }
})
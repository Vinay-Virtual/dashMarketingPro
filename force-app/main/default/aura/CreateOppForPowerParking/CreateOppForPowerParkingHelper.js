({
    getRecordTypeId : function(component, objectApiName, recordDevName) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: objectApiName,
            devName: recordDevName
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                if(objectApiName == 'Opportunity'){
                    component.set("v.oppRecordTypeId", response.getReturnValue());    
                } else if(objectApiName == 'Contact'){
                    component.set("v.conRecordTypeId", response.getReturnValue());    
                } else if(objectApiName == 'Account'){
                    component.set("v.accRecordTypeId", response.getReturnValue());    
                } else if(objectApiName == 'Site_Information__c'){
                    component.set("v.locRecordTypeId", response.getReturnValue());    
                }
            }
        });
        $A.enqueueAction(action);
    }
})
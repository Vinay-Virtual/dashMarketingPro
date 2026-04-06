({
    getParkImages : function(component, searchVal, regionVal) {
        var parkingName = component.get('v.parkingName');
        var action = component.get("c.getParkingLocations");
        action.setParams({parkingName: parkingName, searchVal:searchVal, regionVal:regionVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('images');
                console.log(response.getReturnValue().length)
                if(response.getReturnValue().length > 0){
                    component.set("v.dataFound", true);
                } else {
                    component.set("v.dataFound", false);
                }
                component.set("v.images", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getRecordTypeId : function(component) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: component.get('v.objectApiName'),
            devName: component.get("v.recordTypeDevName")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.recordTypeId", response.getReturnValue());  
            }
        });
        $A.enqueueAction(action);
    }
})
({
    getRecordTypeId : function(component) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: 'Lead',
            devName: component.get("v.recordType")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                component.set("v.recordTypeId", response.getReturnValue());
                this.getParkingLocations(component);
            }
        });
        $A.enqueueAction(action);
    },
    getParkingLocations: function(component) {
        var action = component.get("c.getParkingLocations");
        action.setParams({
            tenantName: component.get("v.tenantName")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                component.set("v.locationData", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
})
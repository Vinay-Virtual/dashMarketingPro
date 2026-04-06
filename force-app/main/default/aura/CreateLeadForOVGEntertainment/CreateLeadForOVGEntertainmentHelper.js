({
    getVenues : function(component) {
        console.log(component.get("v.profileToShow"))
        var action = component.get("c.getVenues");
        action.setParams({
            tenantName: component.get("v.tenantName"),
            profileToShow: component.get("v.profileToShow")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('venueData==>')
                console.log(response.getReturnValue())
                component.set('v.venueData', response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getRecordType: function(component){
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: 'Lead',
            devName: component.get("v.recordType")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.recordTypeId", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getParkingLocations: function(component, selectedVenue) {
        var action = component.get("c.getParkingLocations");
        action.setParams({
            tenantName: component.get("v.tenantName"),
            venue: selectedVenue
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                component.set("v.locationData", response.getReturnValue());
                component.set("v.showLocation","display:block");
            }
        });
        $A.enqueueAction(action);
    },
})
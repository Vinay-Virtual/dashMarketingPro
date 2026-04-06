({
    getParkImages : function(component, searchVal, venueVal) {
        var parkingName = component.get('v.parkingName');
        var action = component.get("c.getParkingLocations");
        action.setParams({parkingName: parkingName, searchVal:searchVal, regionVal:venueVal});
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
    getVenueData: function(component){
        var action = component.get("c.getVenueList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('venues')
                console.log(response.getReturnValue())
                component.set("v.venueData", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    }
})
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
    setDropdownFilter: function(component){
         var action = component.get('c.getFilterData');
        action.setParams({objName:'Parking Location',recordType: 'INterstate Parking'});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var record = records[0];
                console.log('record==>',record);
                var regionVal = record.Location_City__c.split(';');
                component.set('v.regionData', regionVal);
            }
        })
        $A.enqueueAction(action);
    }
})
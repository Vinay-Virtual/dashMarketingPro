({
    doInit : function(component, event, helper) {
        helper.getVenueData(component);
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: component.get("v.objectApiName"),
            devName: component.get("v.devName")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.recordTypeId", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
        helper.getParkImages(component, '','all');
        
    },
    handleFilterClick: function(component, event, helper){
        var searchVal = component.find("search_val").get("v.value");
        var regionVal = component.find("venue_val").get("v.value");
        helper.getParkImages(component, searchVal,regionVal);
    },
    handleResetClick: function(component, event, helper){
        component.find("search_val").set("v.value",'');
        component.find("venue_val").set("v.value",'all');
        helper.getParkImages(component, '','all');
    }
})
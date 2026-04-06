({
    doInit : function(component, event, helper) {
        helper.setDropdownFilter(component);
        helper.getParkImages(component, '','all');
    },
    handleFilterClick: function(component, event, helper){
        var searchVal = component.find("search_val").get("v.value");
        var regionVal = component.find("region_val").get("v.value");
        helper.getParkImages(component, searchVal,regionVal);
    },
    handleResetClick: function(component, event, helper){
        component.find("search_val").set("v.value",'');
        component.find("region_val").set("v.value",'all');
        helper.getParkImages(component, '','all');
    }
})
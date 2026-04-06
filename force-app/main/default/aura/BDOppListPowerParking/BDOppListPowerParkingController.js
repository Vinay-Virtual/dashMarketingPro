({
    init : function(component, event, helper) {
        var currentUrl = window.location.hostname;
        component.set("v.siteUrl",currentUrl)
        helper.countTotalOpps(component,'all','all','all','all','all',null);
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            {label: 'Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'Name' }}},
            {label: 'Account Name', fieldName: 'accName', type: 'text'},
            {label: 'Contact Name', fieldName: 'conName', type: 'text'},
            {label: 'Contact Email', fieldName: 'conEmail', type: 'text'},
            {label: 'Contact Phone', fieldName: 'conPhone', type: 'text'},
            {label: 'Stage', fieldName: 'StageName', type: 'text'},
            {label: 'Region', fieldName: 'parkingRegion', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            // {label: 'Parking Location Type', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Total Bays', fieldName: 'parkingTotalBays', type: 'text'},
        ]);
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var selectedRowList = [];
        var selectedOpportunityIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            var oppId = selectedRows[i].Id;
            if (!selectedOpportunityIds.includes(oppId)) {
                selectedOpportunityIds.push(oppId);
            }
            selectedRowList.push(selectedRows[i].Email);
        }
        component.set("v.selectedOpportunityIds",selectedOpportunityIds);
        component.set("v.selectedRows",selectedRowList);
        var appEvent = $A.get("e.c:ListSendEmailEvent");               
        appEvent.setParams({
            "templatesFolder": component.get('v.templatesFolder'),
            "listType":'opportunityList',
            "selectedContactId":selectedOpportunityIds,
            "selectedRows":selectedRowList
        });                                               
        appEvent.fire();
    },
    onChangeLocRegion: function(component, helper){
        var regionVal = component.find("loc_region").get("v.value");
        var action = component.get("c.parkingLocationList");
        action.setParams({regionName: regionVal});
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        var stageName = component.find("stage_name").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var locRegion = component.find("loc_region").get("v.value");
        var locBays = component.find("total_bays").get("v.value");
        var locType = '';//component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.fetchOpps(component, component.get('v.offsetRows'), stageName, locVal,locRegion,locType,searchVal)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.oppList', []);
        component.set('v.isLoadAllowed', false);
        var stageName = component.find("stage_name").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var locRegion = component.find("loc_region").get("v.value");
        var locBays = component.find("total_bays").get("v.value");
        var locType = '';//component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.countTotalOpps(component,stageName, locVal,locRegion,locBays,locType,searchVal);
    }
})
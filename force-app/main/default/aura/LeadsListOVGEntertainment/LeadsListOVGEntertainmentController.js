({
    init : function(component, event, helper) {
        var currentUrl = window.location.hostname;
        component.set("v.siteUrl",currentUrl)
        helper.countTotalLeads(component,'all','all','all','all','all',null);
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            {label: 'Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'Name' }}},
            {label: 'Email', fieldName: 'Email', type: 'text'},
            {label: 'Phone', fieldName: 'Phone', type: 'text'},
            {label: 'Company', fieldName: 'Company', type: 'text'},
            {label: 'Venue', fieldName: 'Venue_For_Sharing_Rules__c', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Lead Source', fieldName: 'LeadSource', type: 'text'},
            {label: 'Status', fieldName: 'Status', type: 'text'},
            {label: 'Converted Date', fieldName: 'convertedDate', type: 'text'},
            {label: 'Created Date', fieldName: 'date', type: 'text'},
            {label: '# of Spaces', fieldName: 'of_Spaces__c', type: 'text'},
            {label: 'Estimated Start Timeframe', fieldName: 'Estimated_Start_Timeframe__c', type: 'text'}
        ]);
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            var contId = selectedRows[i].Id;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].Email);
        }
        component.set("v.selectedContactIds",selectedContactIds);
        component.set("v.selectedRows",selectedRowList);
        var appEvent = $A.get("e.c:ListSendEmailEvent");               
        appEvent.setParams({
            "templatesFolder": component.get('v.templatesFolder'),
            "listType":'LeadList',
            "selectedContactId":selectedContactIds,
            "selectedRows":selectedRowList
        });                                               
        appEvent.fire();
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        var stateVal = component.find("subs_state").get("v.value");
        var venueVal = component.find("venue").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("lead_source").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.fetchLeads(component, component.get('v.offsetRows'), stateVal, venueVal, locVal, productVal, dateVal,searchVal)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.set('v.isLoadAllowed', false);
        var stateVal = component.find("subs_state").get("v.value");
        var venueVal = component.find("venue").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("lead_source").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.countTotalLeads(component,stateVal,venueVal,locVal,productVal,dateVal,searchVal);
    },
    changeVenue: function(component, event, helper){
        component.find("park_location").set("v.value", "all")
        var venueVal = component.find("venue").get("v.value");
        console.log('venueVal==>'+venueVal);
        helper.locationFilter(component,venueVal);
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.find("subs_state").set("v.value",'all');
        component.find("venue").set("v.value",'all');
        component.find("park_location").set("v.value",'all');
        component.find("lead_source").set("v.value",'');
        component.find("created_date").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        helper.countTotalLeads(component,'all','all','all','all','all',null);
    }
})
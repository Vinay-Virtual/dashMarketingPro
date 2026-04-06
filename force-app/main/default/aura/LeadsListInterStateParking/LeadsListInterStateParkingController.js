({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,component.get("v.locationObjectApiName"),component.get("v.locationRecordTypeDevName"));
        helper.getRecordTypeId(component,component.get("v.objectApiName"),component.get("v.recordTypeDevName"));
        helper.countTotalLeads(component,'all','all', 'all', 'all','all','all','');
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            // {label: 'Id', fieldName: 'Id', type: 'text'},
            {label: 'Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'Name' }, target: '_blank'}},
            {label: 'Email', fieldName: 'Email', type: 'text'},
            {label: 'Phone', fieldName: 'Phone', type: 'text'},
            {label: 'Company', fieldName: 'Company', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Lead Source', fieldName: 'LeadSource', type: 'text'},
            {label: 'Status', fieldName: 'Status', type: 'text'},
            {label: 'Converted Date', fieldName: 'convertedDate', type: 'text'},
            {label: 'Created Date', fieldName: 'date', type: 'text'},
            {label: '# of Spaces', fieldName: 'of_Spaces__c', type: 'text'},
            {label: 'Estimated Start Timeframe', fieldName: 'Estimated_Start_Timeframe__c', type: 'text'}
        ]);
        // helper.fetchLeads(component, component.get('v.offsetRows'),'all','all','all','all','new');
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            // console.log(selectedRows[i].contEmail)
            var contId = selectedRows[i].Id;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].Email);
        }
        // alert("You selected: " + selectedRows[i].Id);
        //console.log('35 selectedContactIds==>'+selectedContactIds)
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
        var statusVal = component.find("subs_state").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var sourceVal = component.find("lead_source").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var regionVal = component.find("region_val").get("v.value");
        var stateVal = component.find("state_val").get("v.value");
        helper.fetchLeads(component, component.get('v.offsetRows'),statusVal,sourceVal,stateVal,regionVal,locVal,dateVal,searchVal)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.set('v.isLoadAllowed', false);
        var statusVal = component.find("subs_state").get("v.value");
        var sourceVal = component.find("lead_source").get("v.value");
        var stateVal = component.find("state_val").get("v.value");
        var regionVal = component.find("region_val").get("v.value");
        var locVal = component.find("park_location").get("v.value");        
        var dateVal = component.find("created_date").get("v.value");
        var searchVal = component.find("search_val").get("v.value");        
        //console.log(statusVal +'=='+ sourceVal +'=='+ stateVal +'--'+regionVal +'--'+locVal +'--'+dateVal +'--'+searchVal);
        helper.countTotalLeads(component,statusVal,sourceVal,stateVal,regionVal,locVal,dateVal,searchVal);
        // helper.fetchLeads(component, 0 , stateVal, locVal,productVal,dateVal,'filter')
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.find("subs_state").set("v.value",'all');
        component.find("lead_source").set("v.value",'all');
        component.find("state_val").set("v.value",'all');
        component.find("region_val").set("v.value",'all');        
        component.find("park_location").set("v.value",'all');        
        component.find("created_date").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        helper.countTotalLeads(component,'all','all', 'all', 'all','all','all','');
    },
    onChangeState: function(component, event, helper){
        var selectedState = component.find("state_val").get("v.value");
        helper.cityFilter(component, selectedState)
        helper.locationFilter(component, selectedState, 'all')
    },
    onChangeCity: function(component, event, helper){
        var selectedState = component.find("state_val").get("v.value");
        var selectedCity = component.find("region_val").get("v.value");
        helper.locationFilter(component, selectedState, selectedCity)
    }
})
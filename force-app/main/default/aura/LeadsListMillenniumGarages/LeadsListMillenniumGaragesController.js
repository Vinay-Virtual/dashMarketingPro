({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,'Lead');
        helper.countTotalLeads(component,'all','all','all','all','all',null);
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            {label: 'Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'Name' }}},
            {label: 'Email', fieldName: 'Email', type: 'text'},
            // {label: 'Phone', fieldName: 'Phone', type: 'text'},
            {label: 'Company', fieldName: 'Company', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Lead Source', fieldName: 'LeadSource', type: 'text'},
            {label: 'Page Title', fieldName: 'Page_Title__c', type: 'text'},
            {label: 'Status', fieldName: 'Status', type: 'text'},
            {label: 'Converted Date', fieldName: 'convertedDate', type: 'text'},
            {label: 'Created Date', fieldName: 'date', type: 'text'},
            {label: 'Product', fieldName: 'Form_Product__c', type: 'text'},
            // {label: 'Estimated Start Timeframe', fieldName: 'Estimated_Start_Timeframe__c', type: 'text'}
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
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("lead_source").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var formProductVal = component.find("form_product").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.fetchLeads(component, component.get('v.offsetRows'), stateVal, locVal, productVal, dateVal,formProductVal,searchVal)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.set('v.isLoadAllowed', false);
        var stateVal = component.find("subs_state").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("lead_source").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var formProductVal = component.find("form_product").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.countTotalLeads(component,stateVal, locVal,productVal,dateVal,formProductVal,searchVal);
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.leadList', []);
        component.set('v.isLoadAllowed', false);
        component.find("subs_state").set("v.value",'all');
        component.find("park_location").set("v.value",'all');
        component.find("lead_source").set("v.value",'all');
        component.find("created_date").set("v.value",'all');
        component.find("form_product").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        helper.countTotalLeads(component,'all','all','all','all','all',null);
    }
})
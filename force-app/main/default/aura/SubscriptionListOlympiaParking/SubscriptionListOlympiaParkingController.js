({
    init : function(component, event, helper) {
        var currentUrl = window.location.hostname;
        component.set("v.siteUrl",currentUrl)
        helper.countTotalContacts(component,'all','all',null,'all','all');
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            // {label: 'Id', fieldName: 'Id', type: 'text'},
            {label: 'Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'contactName' }}},
            {label: 'Email', fieldName: 'contactEmail', type: 'text'},
            {label: 'Phone', fieldName: 'contactPhone', type: 'text'},
            {label: 'Park It', fieldName: 'parkIt', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Status', fieldName: 'status', type: 'text'},
            {label: 'Start Date', fieldName: 'startDate', type: 'Date'},
            {label: 'End Date', fieldName: 'endDate', type: 'Date'}
        ]);
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            var contId = selectedRows[i].contactId;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].contactEmail);
        }
        component.set("v.selectedContactIds",selectedContactIds);
        component.set("v.selectedRows",selectedRowList);
        var appEvent = $A.get("e.c:ListSendEmailEvent");               
        appEvent.setParams({
            "templatesFolder": component.get('v.templatesFolder'),
            "listType":'CustomerList',
            "selectedContactId":selectedContactIds,"selectedRows":selectedRowList});                                               
        appEvent.fire();
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        var locVal = component.find("park_location").get("v.value");
        var statusVal = component.find("status_val").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var startdateVal = component.find("start_date").get("v.value");
        var enddateVal = component.find("end_date").get("v.value");
        helper.fetchContacts(component, component.get('v.offsetRows'), locVal, statusVal, searchVal,startdateVal, enddateVal)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.contactList', []);
        var locVal = component.find("park_location").get("v.value");
        var statusVal = component.find("status_val").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var startdateVal = component.find("start_date").get("v.value");
        var enddateVal = component.find("end_date").get("v.value");
        helper.countTotalContacts(component,locVal,statusVal,searchVal,startdateVal, enddateVal);
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.contactList', []);
        component.find("park_location").set("v.value",'all');
        component.find("status_val").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        component.find("start_date").set("v.value",'all');
        component.find("end_date").set("v.value",'all');
        helper.countTotalContacts(component,'all','all',null,'all','all');
    }
})
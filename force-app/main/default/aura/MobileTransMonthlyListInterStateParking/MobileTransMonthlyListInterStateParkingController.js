({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,component.get("v.locationObjectApiName"),component.get("v.locationRecordTypeDevName"));
        helper.getRecordTypeId(component,component.get("v.objectApiName"),component.get("v.recordTypeDevName"));
        helper.countTotalTrans(component,'all',null,'all','','all','all','all');
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            // {label: 'Id', fieldName: 'Id', type: 'text'},
            {label: 'Customer Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'contactName' }, target: '_blank'}},
            {label: 'Vehicle Plate', fieldName: 'Vehicle_Plate__c', type: 'text'},
            {label: 'Source', fieldName: 'Source__c', type: 'text'},
            {label: 'Parking Location', fieldName: 'location', type: 'text'},
            {label: 'Event Name', fieldName: 'Event_Name__c', type: 'text'},
            {label: 'Start Time', fieldName: 'startTime', type: 'Date'},
            {label: 'Transaction Date', fieldName: 'Transaction_Date__c', type: 'Date'},
            {label: 'Paid Amount', fieldName: 'paidAmount', type: 'text'},
            {label: 'Frequency', fieldName: 'contactFrequency', type: 'text'},
        ]);
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        console.log(selectedRows)
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            console.log(selectedRows[i]);
            var contId = selectedRows[i].Contact__c;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].Contact__r.Email);
        }
        // alert("You selected: " + selectedRows[i].Id);
        console.log('35 selectedContactIds==>'+selectedContactIds)
        // var selectedContact = JSON.stringify(Object.assign({}, selectedContactIds));
        // console.log(selectedContact)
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
        var locVal = component.find("park_location").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var transactionDate = component.find("transaction_date").get("v.value");
        var frequancyVal = component.find("frequency").get("v.value");
        var sourceVal = component.find("lead_source").get("v.value");
        var regionVal = component.find("region_val").get("v.value");
        helper.fetchMobTrans(component, component.get('v.offsetRows'), locVal, searchVal,dateVal,transactionDate,frequancyVal,sourceVal,regionVal)
        
    },
    handleFilterClick: function(component, event, helper){
        console.log('sdsd');
        component.set('v.offsetRows',0)
        component.set('v.transList', []);
        component.set('v.isLoadAllowed', false);
        var locVal = component.find("park_location").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var transactionDate = component.find("transaction_date").get("v.value");
        var frequancyVal = component.find("frequency").get("v.value");
        var sourceVal = component.find("lead_source").get("v.value");
        var regionVal = component.find("region_val").get("v.value");
        helper.countTotalTrans(component,locVal,searchVal,dateVal,transactionDate,frequancyVal,sourceVal,regionVal);
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.transList', []);
        component.find("park_location").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        component.find("created_date").set("v.value",'all');
        component.find("transaction_date").set("v.value",'');
        component.find("frequency").set("v.value",'all');
        component.find("lead_source").set("v.value",'all');
        component.find("region_val").set("v.value",'all');
        helper.countTotalTrans(component,'all',null,'all','','all','all','all');
    }
})
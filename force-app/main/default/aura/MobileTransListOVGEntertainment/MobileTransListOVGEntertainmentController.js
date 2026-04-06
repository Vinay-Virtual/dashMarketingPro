({
    init : function(component, event, helper) {
        var currentUrl = window.location.hostname;
        component.set("v.siteUrl",currentUrl)
        helper.countTotalTrans(component,'all','all',null,'all','all','');
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            {label: 'Customer Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'contactName' }}},
            {label: 'Vehicle Plate', fieldName: 'Vehicle_Plate__c', type: 'text'},
            {label: 'Source', fieldName: 'Source__c', type: 'text'},
            {label: 'Venue', fieldName: 'venue', type: 'text'},
            {label: 'Parking Location', fieldName: 'location', type: 'text'},
            {label: 'Event Name', fieldName: 'Event_Name__c', type: 'text'},
            {label: 'Transaction Date', fieldName: 'Transaction_Date__c', type: 'Date'},
            {label: 'Paid Amount', fieldName: 'paidAmount', type: 'text'},
        ]);
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            var contId = selectedRows[i].Contact__c;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].Contact__r.Email);
        }
        component.set("v.selectedContactIds",selectedContactIds);
        component.set("v.selectedRows",selectedRowList);
        var appEvent = $A.get("e.c:ListSendEmailEvent");               
        appEvent.setParams({
            "templatesFolder":component.get('v.templatesFolder'),
            "listType":'CustomerList',
            "selectedContactId":selectedContactIds,
            "selectedRows":selectedRowList
        });                                               
        appEvent.fire();
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        var venueVal = component.find("venue").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var sourceVal = component.find("source").get("v.value");
        var transactionDate = component.find("transaction_date").get("v.value");
        helper.fetchMobTrans(component, component.get('v.offsetRows'), venueVal, locVal, searchVal,sourceVal,dateVal,transactionDate)
        
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.transList', []);
        var venueVal = component.find("venue").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        var dateVal = component.find("created_date").get("v.value");
        var sourceVal = component.find("source").get("v.value");
        var transactionDate = component.find("transaction_date").get("v.value");
        helper.countTotalTrans(component,venueVal,locVal,searchVal,sourceVal,dateVal,transactionDate);
    },
    changeVenue: function(component, event, helper){
        component.find("park_location").set("v.value", "all")
        var venueVal = component.find("venue").get("v.value");
        console.log('venueVal==>'+venueVal);
        helper.locationFilter(component,venueVal);
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.transList', []);
        component.find("venue").set("v.value",'all');
        component.find("park_location").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        component.find("created_date").set("v.value",'all');
        component.find("source").set("v.value",'all');
        component.find("transaction_date").set("v.value",'');
        helper.countTotalTrans(component,'all','all',null,'all','all','');
    }
})
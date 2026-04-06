({
    init : function(component, event, helper) {
        var currentUrl = window.location.hostname;
        component.set("v.siteUrl",currentUrl)
        helper.countTotalContacts(component,'all','all','all',null);
        helper.setDropdownFilter(component);
        component.set('v.mycolumns', [
            // {label: 'Id', fieldName: 'Id', type: 'text'},
            {label: 'Contact Name', fieldName: 'linkName', type: 'url', typeAttributes: {label: { fieldName: 'contactName' }, target: '_blank'}},
            {label: 'Email', fieldName: 'contactEmail', type: 'text'},
            {label: 'Phone', fieldName: 'contactPhone', type: 'text'},
            {label: 'Subscription Name', fieldName: 'subsName', type: 'text'},
            {label: 'Product', fieldName: 'subComponents', type: 'text'},
            {label: 'Subscription Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Subscription State', fieldName: 'subsState', type: 'text'},
            {label: 'Qty Mobile Transactions', fieldName: 'totalMobTrans', type: 'text'},
            {label: 'Activated At', fieldName: 'activatedAt', type: 'Date'},
            {label: 'Canceled At', fieldName: 'canceledAt', type: 'Date'}
        ]);
        // helper.fetchContacts(component, component.get('v.offsetRows'),'all','all','all','new');
    },
    getSelectedName: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        console.log(selectedRows)
        var selectedRowList = [];
        var selectedContactIds = [];
        // Display that fieldName of the selected rows
        for (var i = 0; i < selectedRows.length; i++){
            // console.log(selectedRows[i].contEmail)
            var contId = selectedRows[i].contactId;
            if (!selectedContactIds.includes(contId)) {
                selectedContactIds.push(contId);
            }
            selectedRowList.push(selectedRows[i].contactEmail);
        }
        // alert("You selected: " + selectedRows[i].Id);
        console.log('35 selectedContactIds==>'+selectedContactIds)
        // var selectedContact = JSON.stringify(Object.assign({}, selectedContactIds));
        // console.log(selectedContact)
        component.set("v.selectedContactIds",selectedContactIds);
        component.set("v.selectedRows",selectedRowList);
        var appEvent = $A.get("e.c:ListSendEmailEvent");               
        appEvent.setParams({
            "templatesFolder":'PowerParkingEmailTemplates',
            "listType":'CustomerList',"selectedContactId":selectedContactIds,"selectedRows":selectedRowList});                                               
        appEvent.fire();
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        var stateVal = component.find("subs_state").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("product_name").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.fetchContacts(component, component.get('v.offsetRows'), stateVal, locVal, productVal, searchVal)
        
    },
    loadMoreData1: function (component, event, helper) {
        console.log('hiii')
        //Display a spinner to signal that data is being loaded
        // event.getSource().set("v.isLoading", true);
        // //Display "Loading" when more data is being loaded
        // component.set('v.loadMoreStatus', 'Loading');
        var totalOffSet = component.get('v.offsetRows');
        helper.fetchContacts(component, component.get('v.offsetRows'))
            .then($A.getCallback(function (data) {
                console.log(data)
        //         if (component.get('v.contactList').length >= component.get('v.totalNumberOfRows')) {
        //             component.set('v.enableInfiniteLoading', false);
        //             component.set('v.loadMoreStatus', 'No more data to load');
        //         } else {
        //             var currentData = component.get('v.contactList');
        //             //Appends new data to the end of the table
        //             var newData = currentData.concat(data);
        //             component.set('v.contactList', newData);
        //             component.set('v.loadMoreStatus', '');
        //         }
        //         event.getSource().set("v.isLoading", false);
            }));
    },
    handleFilterClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.contactList', []);
        var stateVal = component.find("subs_state").get("v.value");
        var locVal = component.find("park_location").get("v.value");
        var productVal = component.find("product_name").get("v.value");
        var searchVal = component.find("search_val").get("v.value");
        helper.countTotalContacts(component,stateVal, locVal,productVal,searchVal);
        //helper.fetchContacts(component, 0 , stateVal, locVal,productVal,'filter')
    },
    handleResetClick: function(component, event, helper){
        component.set('v.offsetRows',0)
        component.set('v.contactList', []);
        component.find("subs_state").set("v.value",'all');
        component.find("park_location").set("v.value",'all');
        component.find("product_name").set("v.value",'all');
        component.find("search_val").set("v.value",'');
        helper.countTotalContacts(component,'all','all','all',null);
    }
})
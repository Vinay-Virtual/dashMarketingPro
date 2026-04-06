({
    countTotalContacts: function(component,locVal,statusVal,searchVal,startdateVal,enddateVal) {
        var action = component.get("c.countTotalContactList");
        action.setParams({locVal:locVal,statusVal:statusVal,searchVal:searchVal,startdateVal:startdateVal,enddateVal:enddateVal});
        action.setCallback(this, function(response) {
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchContacts(component, 0, locVal, statusVal, searchVal,startdateVal, enddateVal)
        })
        $A.enqueueAction(action);
    },

    fetchContacts : function(component, offsetRows, locVal, statusVal, searchVal,startdateVal, enddateVal) {
        component.set("v.loaded",true);
        var siteName = component.get("v.siteName");
        var currentUrl = component.get("v.siteUrl");
        var action = component.get("c.getSubscriptionList");
        action.setParams({offsetRecords: offsetRows,locVal:locVal, statusVal: statusVal,searchVal:searchVal,startdateVal:startdateVal,enddateVal:enddateVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    if(currentUrl.includes('site'))
                    {
                        var newUrl = 'https://'+currentUrl+'/'+siteName+'/s/contact/'+record.contactId;
                    } else {
                        var newUrl = 'https://'+currentUrl+'/lightning/r/Contact/'+record.contactId+'/view';
                    }
                    record.linkName = newUrl;
                    record.CheckBool = false;
                });   
                var currentData = component.get('v.contactList');
                var concatData = currentData.concat(records);
                component.set('v.contactList', concatData);
                var totalLoaded = concatData.length;
                component.set("v.totalLoadedRows", totalLoaded);
                component.set('v.offsetRows',totalLoaded);
                var totalNumberOfRows = component.get("v.totalNumberOfRows");
                if(totalLoaded < totalNumberOfRows){
                    component.set("v.isLoadAllowed",true);
                } else {
                    component.set("v.isLoadAllowed",false);
                }
                component.set('v.loadMoreStatus', '');
                component.set("v.loaded",false);
            }            
        });
        $A.enqueueAction(action);
    },

    setDropdownFilter: function(component){
        var action = component.get("c.parkingLocationList");
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var action = component.get("c.getPicklistValues");
        action.setParams({parentObject:'Parkit_Monthly_Subscription__c',fieldName:'Status__c'});
        action.setCallback(this, function(response) {
            component.set("v.statusData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var dateData = [{'name':'Today','value':'TODAY'},{'name':'Yesterday','value':'YESTERDAY'},{'name':'Last 7 days','value':'LAST_N_DAYS:7'},{'name':'This Month','value':'This_Month'},{'name':'Last Month','value':'Last_Month'},{'name':'Last 60 days','value':'LAST_N_DAYS:60'},{'name':'Last 90 days','value':'LAST_N_DAYS:90'}];
        component.set("v.dateData",dateData);
    }
})
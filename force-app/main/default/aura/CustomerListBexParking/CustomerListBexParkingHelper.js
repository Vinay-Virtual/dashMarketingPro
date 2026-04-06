({
    countTotalContacts: function(component,stateVal, locVal,productVal,searchVal) {
        var action = component.get("c.countTotalContactList");
        action.setParams({stateVal:stateVal,locVal:locVal,productVal:productVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchContacts(component, 0, stateVal, locVal, productVal, searchVal)
        })
        $A.enqueueAction(action);
    },

    fetchContacts : function(component, offsetRows, stateVal, locVal, productVal, searchVal) {
        component.set("v.loaded",true);
        var currentUrl = component.get("v.siteUrl");
        var action = component.get("c.getContactList");
        action.setParams({offsetRecords: offsetRows,stateVal:stateVal,locVal:locVal, productVal: productVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    var newUrl = 'https://'+currentUrl+'/lightning/r/Contact/'+record.contactId+'/view';
                    /*if(currentUrl.includes('site'))
                    {
                        var newUrl = 'https://'+currentUrl+'/PowerParking/s/contact/'+record.contactId;
                    } else {
                        var newUrl = 'https://'+currentUrl+'/lightning/r/Contact/'+record.contactId+'/view';
                    }*/
                    record.linkName = newUrl;
                    record.CheckBool = false;
                });   
                var currentData = component.get('v.contactList');
                var concatData = currentData.concat(records);
                component.set('v.contactList', concatData);
                var totalLoaded = concatData.length;
                console.log('totalLoaded==>'+totalLoaded)
                component.set("v.totalLoadedRows", totalLoaded);
                component.set('v.offsetRows',totalLoaded);
                var totalNumberOfRows = component.get("v.totalNumberOfRows");
                console.log('totalNumberOfRows==>'+totalNumberOfRows);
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
        var stateData = [{'name':'Active','value':'active'},{'name':'Canceled','value':'canceled'},{'name':'Past Due','value':'past_due'},{'name':'On Hold','value':'on_hold'}];
        component.set("v.stateData",stateData);
        var action = component.get("c.parkingLocationList");
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var action = component.get("c.productsList");
        action.setCallback(this, function(response) {
            component.set("v.productData",response.getReturnValue());
        })
        $A.enqueueAction(action);
    }
})
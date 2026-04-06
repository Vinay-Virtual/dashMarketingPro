({
    countTotalTrans: function(component,venueVal,locVal,searchVal,sourceVal, dateVal,transactionDate) {
        var monthly = true;
        var action = component.get("c.countTotalTransList");
        action.setParams({venueVal:venueVal,locVal:locVal,searchVal:searchVal,sourceVal:sourceVal,dateVal:dateVal,transactionDate:transactionDate,monthly:monthly});
        action.setCallback(this, function(response) {
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchMobTrans(component, 0, venueVal,locVal, searchVal, sourceVal,dateVal,transactionDate,monthly);
        })
        $A.enqueueAction(action);
    },

    fetchMobTrans : function(component, offsetRows, venueVal, locVal, searchVal, sourceVal, dateVal, transactionDate,monthly) {
        component.set("v.loaded",true);
        var action = component.get("c.getMobTransList");
        action.setParams({offsetRecords: offsetRows,venueVal:venueVal, locVal:locVal, searchVal: searchVal,sourceVal:sourceVal, dateVal:dateVal,transactionDate:transactionDate,monthly:monthly});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    record.linkName = '/'+record.Contact__c;
                    var amount = record.Paid_Amount__c;
                    record.contactName = record.Contact__r.Name;
                    record.location = record.Parking_Location__c != null ? record.Parking_Location__r.Name : '';
                    record.venue = record.Venue__c != null ? record.Venue__r.Name : '';
                    record.paidAmount = amount != null ? '$'+''+parseFloat(amount).toFixed(2) : '';
                    if(record.Start_Time__c != null){
                        record.startTime = $A.localizationService.formatDateTime(record.Start_Time__c, "MMMM dd, yyyy");
                    }
                    record.CheckBool = false;
                });   
                var currentData = component.get('v.transList');
                var concatData = currentData.concat(records);
                component.set('v.transList', concatData);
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
         var action = component.get('c.getFilterData');
        action.setParams({objName:'Transaction',recordType: 'OVG Entertainment'});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var record = records[0];
                console.log('record==>',record);
                var sourceVal = record.Transaction_Source__c.split(';');
                component.set('v.sourceData', sourceVal);
            }
        })
        $A.enqueueAction(action);

        var action = component.get("c.getVenueList");
        action.setCallback(this, function(response) {
            component.set("v.venueData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        this.locationFilter(component,'all');
        var createdDateData = [{'name':'Today','value':'TODAY'},{'name':'Yesterday','value':'YESTERDAY'},{'name':'Last 7 days','value':'LAST_N_DAYS:7'},{'name':'This Month','value':'This_Month'},{'name':'Last Month','value':'Last_Month'},{'name':'Last 60 days','value':'LAST_N_DAYS:60'},{'name':'Last 90 days','value':'LAST_N_DAYS:90'}];
        component.set("v.createdDateData",createdDateData);
    },
    locationFilter: function(component, filterVal){
        console.log('helper==>'+filterVal);
        var action = component.get("c.parkingLocationList");
        action.setParams({filterVal:filterVal});
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
    }
})
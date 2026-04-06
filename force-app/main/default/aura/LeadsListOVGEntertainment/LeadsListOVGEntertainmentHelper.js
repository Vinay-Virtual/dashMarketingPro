({
    countTotalLeads: function(component,statusVal, venueVal, locVal,sourceVal,dateVal,searchVal) {
        console.log(statusVal+','+ locVal+","+sourceVal+","+dateVal+","+searchVal)
        var action = component.get("c.countTotalLeadList");
        action.setParams({statusVal:statusVal,venueVal:venueVal,locVal:locVal,sourceVal:sourceVal,dateVal:dateVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            console.log(response.getReturnValue())
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchLeads(component, 0, statusVal, venueVal, locVal,sourceVal,dateVal,searchVal)
        })
        $A.enqueueAction(action);
    },

    fetchLeads : function(component, offsetRows, statusVal, venueVal, locVal, sourceVal, dateVal,searchVal) {
        component.set("v.loaded",true);
        var action = component.get("c.getLeadList");
        action.setParams({offsetRecords: offsetRows,statusVal:statusVal,venueVal:venueVal, locVal:locVal, sourceVal: sourceVal,dateVal:dateVal,searchVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    record.linkName =  '/' + record.Id;
                    record.CheckBool = false;
                    record.date = $A.localizationService.formatDate(record.CreatedDate, "MMMM dd, yyyy");
                    if(record.ConvertedDate != null){
                        record.convertedDate = $A.localizationService.formatDate(record.ConvertedDate, "MMMM dd, yyyy");
                    }
                    if(record.Parking_Location__c != null){
                        record.parkingLocation = record.Parking_Location__r.Name;
                    }
                });   
                var currentData = component.get('v.leadList');
                var concatData = currentData.concat(records);
                component.set('v.leadList', concatData);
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
        action.setParams({objName:'Lead',recordType: 'OVG Entertainment'});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var record = records[0];
                console.log('record==>',record);
                var sourceVal = record.Lead_Source__c.split(';');
                var statusVal = record.Lead_Status__c.split(';');
                component.set('v.leadSourceData', sourceVal);
                component.set("v.statusData",statusVal);
            }
        })
        $A.enqueueAction(action);

        var action = component.get("c.getVenueList");
        action.setCallback(this, function(response) {
            component.set("v.venueData",response.getReturnValue());
        })
        this.locationFilter(component,'all');
        $A.enqueueAction(action);
       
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
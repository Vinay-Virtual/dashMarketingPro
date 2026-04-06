({
    countTotalLeads: function(component,statusVal, sourceVal, stateVal, regionVal ,locVal,dateVal,searchVal) {
        console.log('helper count==>'+statusVal+','+ locVal+","+sourceVal+","+dateVal+","+searchVal+","+regionVal)
        var action = component.get("c.countTotalLeadList");
        action.setParams({statusVal:statusVal, sourceVal:sourceVal, stateVal:stateVal, regionVal:regionVal, locVal:locVal,dateVal:dateVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            console.log(response.getReturnValue())
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchLeads(component, 0, statusVal, sourceVal, stateVal, regionVal ,locVal,dateVal,searchVal)
        })
        $A.enqueueAction(action);
    },
    fetchLeads : function(component, offsetRows, statusVal, sourceVal, stateVal, regionVal ,locVal,dateVal,searchVal) {
        console.log('helper count==>'+statusVal+','+ locVal+","+sourceVal+","+dateVal+","+searchVal+","+regionVal)
        component.set("v.loaded",true);
        var action = component.get("c.getLeadList");
        action.setParams({offsetRecords: offsetRows,statusVal:statusVal, sourceVal:sourceVal, stateVal:stateVal, regionVal:regionVal, locVal:locVal,dateVal:dateVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                records.forEach(function(record) {
                    record.linkName =  '/' + record.Id;
                    record.CheckBool = false;
                    record.date = $A.localizationService.formatDate(record.CreatedDate, "MMMM dd, yyyy");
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
        var action = component.get("c.getLeadPicklistValues");
        action.setParams({parentObject:'Lead',fieldName:'Status'});
        action.setCallback(this, function(response) {
            component.set("v.statusData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var stateAction = component.get("c.stateList");
        stateAction.setCallback(this, function(response) {
            //console.log('State Data==>');
            //console.log(response.getReturnValue())
            component.set("v.stateData",response.getReturnValue());
        })
        $A.enqueueAction(stateAction);
        this.cityFilter(component, 'all');
        this.locationFilter(component, 'all','all');
        var leadSourceData = [{'name':'Inside Sales','value':'Inside Sales'},{'name':'Website','value':'Website'},{'name':'Campaign','value':'Campaign'},{'name':'On-Site QR Code','value':'On-Site QR Code'},{'name':'Flyer','value':'Flyer'}];
        component.set("v.leadSourceData",leadSourceData);
        var createdDateData = [{'name':'Today','value':'TODAY'},{'name':'Yesterday','value':'YESTERDAY'},{'name':'Last 7 days','value':'LAST_N_DAYS:7'},{'name':'This Month','value':'This_Month'},{'name':'Last Month','value':'Last_Month'},{'name':'Last 60 days','value':'LAST_N_DAYS:60'},{'name':'Last 90 days','value':'LAST_N_DAYS:90'}];
        component.set("v.createdDateData",createdDateData);
    },
    cityFilter: function(component, selectedState){
        var cityAction = component.get("c.cityList");
        cityAction.setParams({selectedState: selectedState});
        cityAction.setCallback(this, function(response) {
            component.set("v.cityData",response.getReturnValue());
            component.find("region_val").set("v.value",'all');
        })
        $A.enqueueAction(cityAction);
    },
    locationFilter: function(component, selectedState, selectedCity){
        var locationAction = component.get("c.parkingLocationList");
        locationAction.setParams({selectedState: selectedState, selectedCity:selectedCity});
        locationAction.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
            component.find("park_location").set("v.value",'all');
        })
        $A.enqueueAction(locationAction);
    }
})
({
     countTotalLeads: function(component,statusVal, locVal,sourceVal,dateVal,productVal,searchVal) {
        console.log(statusVal+','+ locVal+","+sourceVal+","+dateVal+","+searchVal)
        var action = component.get("c.countTotalLeadList");
        action.setParams({statusVal:statusVal,locVal:locVal,sourceVal:sourceVal,dateVal:dateVal,productVal:productVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            console.log(response.getReturnValue())
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchLeads(component, 0, statusVal, locVal,sourceVal,dateVal,productVal,searchVal)
        })
        $A.enqueueAction(action);
    },

    fetchLeads : function(component, offsetRows, statusVal, locVal, sourceVal, dateVal,productVal, searchVal) {
        console.log(statusVal+','+ locVal+","+sourceVal+","+dateVal+","+searchVal)
        component.set("v.loaded",true);
        var action = component.get("c.getLeadList");
        action.setParams({offsetRecords: offsetRows,statusVal:statusVal,locVal:locVal, sourceVal: sourceVal,dateVal:dateVal,productVal:productVal,searchVal:searchVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state==>'+state)
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                //console.log(records)
                records.forEach(function(record) {
                    //console.log(record.Parking_Location__c)
                    record.linkName = '/' + record.Id;
                    record.CheckBool = false;
                    record.date = $A.localizationService.formatDate(record.CreatedDate, "MMMM dd, yyyy");
                     if(record.ConvertedDate != null){
                        record.convertedDate = $A.localizationService.formatDate(record.ConvertedDate, "MMMM dd, yyyy");
                    }
                    if(record.Parking_Location__c == undefined){
                        record.parkingLocation = '--';
                    } else if(record.Parking_Location__r == undefined){
                        record.parkingLocation = '--';
                    } else {
                        record.parkingLocation = record.Parking_Location__r.Name;
                    }
                });   
                var currentData = component.get('v.leadList');
                var concatData = currentData.concat(records);
                component.set('v.leadList', concatData);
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
        var action = component.get('c.getFilterData');
        action.setParams({objName:'Lead',recordType: 'BEX Parking'});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var record = records[0];
                console.log('record==>',record);
                var sourceVal = record.Lead_Source__c.split(';');
                var statusVal = record.Lead_Status__c.split(';');
                var productIntVal = record.Lead_New_Product_Interest__c.split(';');
                component.set('v.leadSourceData', sourceVal);
                component.set("v.statusData",statusVal);
                component.set("v.productInterestData",productIntVal);
            }
        })
        $A.enqueueAction(action);

        var action = component.get("c.parkingLocationList");
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
       
        // var action = component.get("c.getLeadPicklistValues");
        // action.setParams({parentObject:'Lead',fieldName:'New_Product_Interest__c'});
        // action.setCallback(this, function(response) {
        //     component.set("v.productInterestData",response.getReturnValue());
        // })
        // $A.enqueueAction(action);
        var createdDateData = [{'name':'Today','value':'TODAY'},{'name':'Yesterday','value':'YESTERDAY'},{'name':'Last 7 days','value':'LAST_N_DAYS:7'},{'name':'This Month','value':'This_Month'},{'name':'Last Month','value':'Last_Month'},{'name':'Last 60 days','value':'LAST_N_DAYS:60'},{'name':'Last 90 days','value':'LAST_N_DAYS:90'}];
        component.set("v.createdDateData",createdDateData);
    }
})
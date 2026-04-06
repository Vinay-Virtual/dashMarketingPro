({
    countTotalTrans: function(component,locVal,searchVal,dateVal,transactionDate,frequancyVal,sourceVal,regionVal) {
        var monthly = true;
        var action = component.get("c.countTotalTransList");
        action.setParams({locVal:locVal,searchVal:searchVal,dateVal:dateVal,transactionDate:transactionDate,frequancyVal:frequancyVal,sourceVal:sourceVal,regionVal:regionVal,monthly:monthly});
        action.setCallback(this, function(response) {
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchMobTrans(component, 0, locVal, searchVal, dateVal,transactionDate,frequancyVal,sourceVal,regionVal,monthly);
        })
        $A.enqueueAction(action);
    },
    fetchMobTrans : function(component, offsetRows, locVal, searchVal, dateVal,transactionDate,frequancyVal,sourceVal,regionVal,monthly) {
        console.log('searchVal==>'+searchVal)
        component.set("v.loaded",true);
        var action = component.get("c.getMobTransList");
        action.setParams({offsetRecords: offsetRows,locVal:locVal, searchVal: searchVal,dateVal:dateVal,transactionDate:transactionDate,frequancyVal:frequancyVal,sourceVal:sourceVal,regionVal:regionVal,monthly:monthly});
        var siteUrl = component.get('v.siteUrl');
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                console.log(records)
                records.forEach(function(record) {
                    var amount = record.Paid_Amount__c;
                    record.linkName = '/' + record.Contact__c;
                    record.contactName = record.Contact__r.Name;
                    record.contactFrequency = record.Contact__r.Frequency__c;
                    record.location = record.Parking_Location__c != null ? record.Parking_Location__r.Name : '';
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
    getRecordTypeId : function(component, objectApiName, recordTypeDevName) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: objectApiName,
            devName: recordTypeDevName
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                if(objectApiName == 'Site_Information__c'){
                    component.set("v.locationRecordTypeId", response.getReturnValue());    
                }
                if(objectApiName == 'Lead'){
                    component.set("v.recordTypeId", response.getReturnValue());    
                }
            }
        });
        $A.enqueueAction(action);
    },
    setDropdownFilter: function(component){
        var action = component.get('c.getFilterData');
        action.setParams({objName:'Transaction',recordType: 'Interstate Parking'});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var record = records[0];
                console.log('record==>',record);
                var sourceVal = record.Transaction_Source__c.split(';');
                var frequencyVal = record.Transaction_Frequency__c.split(';');
                component.set('v.sourceData', sourceVal);
                component.set('v.frequencyData', frequencyVal);
            }
        })
        $A.enqueueAction(action);

        var action = component.get("c.parkingLocationList");
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var createdDateData = [{'name':'Today','value':'TODAY'},{'name':'Yesterday','value':'YESTERDAY'},{'name':'Last 7 days','value':'LAST_N_DAYS:7'},{'name':'This Month','value':'This_Month'},{'name':'Last Month','value':'Last_Month'},{'name':'Last 60 days','value':'LAST_N_DAYS:60'},{'name':'Last 90 days','value':'LAST_N_DAYS:90'}];
        component.set("v.createdDateData",createdDateData);
    }
})
({
    countTotalOpps: function(component,stageName, locVal,locRegion,locBays,locType,searchVal) {
        console.log(stageName+','+ locVal+","+locRegion+","+locBays+","+searchVal)
        var action = component.get("c.countTotalOppList");
        action.setParams({stageName:stageName,locVal:locVal,locRegion:locRegion,locBays:locBays,locType:locType,searchVal:searchVal});
        action.setCallback(this, function(response) {
            console.log(response.getReturnValue())
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchOpps(component, 0, stageName, locVal,locRegion,locBays,locType,searchVal)
        })
        $A.enqueueAction(action);
    },

    fetchOpps : function(component, offsetRows, stageName, locVal,locRegion,locBays,locType,searchVal) {
        component.set("v.loaded",true);
        var siteName = component.get("v.siteName");
        var currentUrl = component.get("v.siteUrl");
        var action = component.get("c.getOppList");
        action.setParams({offsetRecords: offsetRows,stageName:stageName,locVal:locVal, locRegion: locRegion,locBays:locBays,locType:locType,searchVal:searchVal});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                console.log(records)
                records.forEach(function(record) {
                    if(currentUrl.includes('site'))
                    {
                        var newUrl = 'https://'+currentUrl+'/'+siteName+'/s/opportunity/'+record.Id;
                    } else {
                        var newUrl = 'https://'+currentUrl+'/lightning/r/Opportunity/'+record.Id+'/view';
                    }
                    record.linkName =  newUrl;
                    record.CheckBool = false;
                    record.date = $A.localizationService.formatDate(record.CreatedDate, "MMMM dd, yyyy");
                    if(record.AccountId != null){
                        record.accName = record.Account.Name;
                    }
                    if(record.Contact__c != null){
                        console.log('cont name==>'+record.Contact__r.Name);
                        record.conName = record.Contact__r.Name;
                        record.conPhone = record.Contact__r.Phone;
                        record.conEmail = record.Contact__r.Email;
                    }
                    if(record.Parking_Location__c != null){
                        record.parkingLocation = record.Parking_Location__r.Name;
                        record.parkingRegion = record.Parking_Location__r.Region_Val__c;
                        record.parkingTotalBays = record.Parking_Location__r.Total_Bays__c;
                    }
                });   
                var currentData = component.get('v.oppList');
                var concatData = currentData.concat(records);
                component.set('v.oppList', concatData);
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
        var action = component.get("c.getPicklistValues");
        action.setParams({parentObject:'Opportunity',fieldName:'StageName'});
        action.setCallback(this, function(response) {
            component.set("v.stateData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var action = component.get("c.parkingLocationList");
        action.setParams({regionName:'all'});
        action.setCallback(this, function(response) {
            component.set("v.locationData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var action = component.get("c.getPicklistValues");
        action.setParams({parentObject:'Site_Information__c',fieldName:'Region_Val__c'});
        action.setCallback(this, function(response) {
            component.set("v.locRegionData",response.getReturnValue());
        })
        $A.enqueueAction(action);
        var baysData = [{'name':'Less than 50','value':'Less than 50'},{'name':'Less than 100','value':'Less than 100'},{'name':'Less than 200','value':'Less than 200'},{'name':'Less than 500','value':'Less than 500'},{'name':'500+','value':'Greater than 500'}];
        component.set("v.baysData",baysData);
    }
})
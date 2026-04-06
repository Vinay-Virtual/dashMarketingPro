({
    countTotalLeads: function(component) {
        var contactId = component.get('v.recordId');
        var action = component.get("c.countTotalLeadList");
        action.setParams({contactId:contactId});
        action.setCallback(this, function(response) {
            console.log(response.getReturnValue())
            component.set("v.totalNumberOfRows",response.getReturnValue());
            this.fetchLeads(component, 0,contactId)
        })
        $A.enqueueAction(action);
    },

    fetchLeads : function(component, offsetRows, contactId) {
        component.set("v.loaded",true);
        var action = component.get("c.getLeadList");
        action.setParams({offsetRecords: offsetRows,contactId:contactId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                console.log(records)
                records.forEach(function(record) {
                    if(record.Parking_Location__c != null){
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
    }
})
({
    getTenantName: function(component){
        var action = component.get("c.getContactTenantName");
        action.setParams({
            contactId: component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var record = response.getReturnValue();
                console.log(record)
                if(record.tenantName != ''){
                    component.set("v.tenantName",record.tenantName)
                    this.getRecordTypes(component);
                }
                component.set("v.accountId",record.accountId)
            }
        });
        $A.enqueueAction(action);
    },
    getRecordTypes : function(component) {
        var tenantName = component.get("v.tenantName");
        if(tenantName == 'BEX Parking'){
            var recordType = 'Add_Bex_Spaces_for_Existing_Monthly_Account';
        }
        else if(tenantName == 'Power Parking'){
            var recordType = 'Add_Power_Spaces_for_Existing_Monthly_Account';
        }
        else {
            var recordType = 'Add_Spaces_for_Existing_Monthly_Account';
        }
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: 'Lead',
            devName: recordType
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.selectedRecordType",response.getReturnValue())
            }
        });
        $A.enqueueAction(action);
    }
})
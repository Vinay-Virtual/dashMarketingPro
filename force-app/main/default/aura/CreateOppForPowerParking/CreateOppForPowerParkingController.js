({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,'Opportunity','Business_Development_Power_Parking');
        helper.getRecordTypeId(component,'Contact','Power_Parking');
        helper.getRecordTypeId(component,'Site_Information__c','Power_Parking');
        helper.getRecordTypeId(component,'Account','Power_Parking');
    },
    /** Opportunity */
    addOpp : function(component, event, helper) {
        component.set('v.isOppOpen',true);
    },
    cancelOpp: function(component, event, helper){
        component.set('v.isOppOpen',false);
    },
    handleOppSubmit: function(component, event, helper) {
        event.preventDefault();
        component.set('v.showOppSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.oppRecordTypeId");
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        // console.log(fields)
        component.find('oppRecordEditFormId').submit(fields);

        /*var err = 0;
        var contactId = component.find('contact_id').get("v.value");
        var location = component.find('location').get("v.value"); 
        var forecaste = component.find('forecaste').get("v.value");
        if(contactId == null || contactId == ''){
            err = 1;
            component.find('notifLib').showToast({
                "title": "Please select Contact",
                "variant": "error"
            });
        }
        else if(location == null || location == ''){
            err = 1;
            component.find('notifLib').showToast({
                "title": "Please select Parking Location",
                "variant": "error"
            });
        }
        else if(forecaste == null || forecaste == ''){
            err = 1;
            component.find('notifLib').showToast({
                "title": "Please select Forecast Category Name",
                "variant": "error"
            });
        }
        if(!err){
            component.set('v.showOppSpinner',true);
            const fields = event.getParam('fields');
            fields.RecordTypeId = component.get("v.oppRecordTypeId");
            fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
            fields.Tenant_Name__c = component.get("v.tenantName");
            console.log(fields)
            component.find('recordEditFormId').submit(fields);
        }*/
    },
    handleOppSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Opportunity created successfully!",
            "variant": "success"
        });
        window.location.reload()    
    },
    handleOppError: function(component, event, helper){ 
        component.set('v.showOppSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        // if(errorMessage == 'Use one of these records?'){
        //     component.find('notifLib').showToast({
        //         "title": "Duplicate record detected!",
        //         "variant": "error"
        //     });
        // }
    },
    /** Contact */
    addCon: function(component, event, helper){
        /** Get all Opp fields value before close modal. So we can set these value again */
        component.set("v.sel_opp_name", component.find('name').get("v.value"))
        component.set("v.sel_opp_date", component.find('close_date').get("v.value"))
        component.set("v.sel_opp_stage", component.find('stage').get("v.value"))
        component.set("v.sel_opp_contact", component.find('contact_id').get("v.value"))
        component.set("v.sel_opp_location", component.find('location').get("v.value"))
        component.set("v.sel_opp_cat", component.find('forecaste').get("v.value"))
        component.set('v.isOppOpen',false);
        component.set('v.isContOpen',true);
        // component.set('v.showConSpinner',true);
    },
    cancelCon: function(component, event, helper){
        component.set('v.isContOpen',false);
        component.set('v.isOppOpen',true);
        component.find('name').set("v.value", component.get("v.sel_opp_name"))
        component.find('close_date').set("v.value", component.get("v.sel_opp_date"))
        component.find('stage').set("v.value", component.get("v.sel_opp_stage"))
        component.find('contact_id').set("v.value", component.get("v.sel_opp_contact"))
        component.find('location').set("v.value", component.get("v.sel_opp_location"))
        component.find('forecaste').set("v.value", component.get("v.sel_opp_cat"))
    },
    handleConSubmit: function(component, event, helper){
        event.preventDefault();
        component.set('v.showConSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.conRecordTypeId");
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        fields.Power_Parking__c = true;
        // console.log(fields)
        component.find('contRecordEditFormId').submit(fields);  
        
    },
    handleConSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Contact created successfully!",
            "variant": "success"
        });
        component.set('v.isOppOpen',true);
        component.set('v.isContOpen',false); 
        component.find('name').set("v.value", component.get("v.sel_opp_name"))
        component.find('close_date').set("v.value", component.get("v.sel_opp_date"))
        component.find('stage').set("v.value", component.get("v.sel_opp_stage"))
        component.find('contact_id').set("v.value", newRecordId)
        component.find('location').set("v.value", component.get("v.sel_opp_location"))
        component.find('forecaste').set("v.value", component.get("v.sel_opp_cat"))
        component.set('v.showConSpinner',false);
    }, 
    handleConError: function(component, event, helper){ 
        component.set('v.showConSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        if(errorMessage == 'Use one of these records?'){
            component.find('notifLib').showToast({
                "title": "Duplicate record detected!",
                "variant": "error"
            });
        }
    },
    /** Account */
    addAcc: function(component, event, helper){
        /** Get all Contact fields value before close modal. So we can set these value again */
        component.set("v.sel_con_first_name", component.find('first_name').get("v.value"))
        component.set("v.sel_con_last_name", component.find('last_name').get("v.value"))
        component.set("v.sel_con_email", component.find('email').get("v.value"))
        component.set("v.sel_con_phone", component.find('phone').get("v.value"))
        component.set("v.sel_con_account_id", component.find('account_id').get("v.value"))
        component.set('v.isContOpen',false);
        component.set('v.isAccOpen',true);
    },
    cancelAcc: function(component, event, helper){
        component.set('v.isAccOpen',false);
        component.set('v.isContOpen',true);
        component.find('first_name').set("v.value", component.get("v.sel_con_first_name"))
        component.find('last_name').set("v.value", component.get("v.sel_con_last_name"))
        component.find('email').set("v.value", component.get("v.sel_con_email"))
        component.find('phone').set("v.value", component.get("v.sel_con_phone"))
        component.find('account_id').set("v.value", component.get("v.sel_con_account_id"))
    },
    handleAccSubmit: function(component, event, helper){
        event.preventDefault();
        component.set('v.showAccSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.accRecordTypeId");
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        fields.Power_Parking__c = true;
        // console.log(fields)
        component.find('accRecordEditFormId').submit(fields); 
    },
    handleAccSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Account created successfully!",
            "variant": "success"
        });
        component.set('v.isContOpen',true);
        component.set('v.isAccOpen',false); 
        component.find('first_name').set("v.value", component.get("v.sel_opp_name"))
        component.find('last_name').set("v.value", component.get("v.sel_opp_date"))
        component.find('email').set("v.value", component.get("v.sel_con_email"))
        component.find('phone').set("v.value", component.get("v.sel_con_phone"))
        component.find('account_id').set("v.value", newRecordId)
        component.set('v.showAccSpinner',false);
    }, 
    handleAccError: function(component, event, helper){ 
        component.set('v.showSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        // if(errorMessage == 'Use one of these records?'){
        //     component.find('notifLib').showToast({
        //         "title": "Duplicate record detected!",
        //         "variant": "error"
        //     });
        // }
    },
    /** Parking Location */
    addLoc: function(component, event, helper){
        /** Get all Opp fields value before close modal. So we can set these value again */
        component.set("v.sel_opp_name", component.find('name').get("v.value"))
        component.set("v.sel_opp_date", component.find('close_date').get("v.value"))
        component.set("v.sel_opp_stage", component.find('stage').get("v.value"))
        component.set("v.sel_opp_contact", component.find('contact_id').get("v.value"))
        component.set("v.sel_opp_location", component.find('location').get("v.value"))
        component.set("v.sel_opp_cat", component.find('forecaste').get("v.value"))

        component.set('v.isOppOpen',false);
        component.set('v.isLocOpen',true); 
    },
    cancelLoc: function(component, event, helper){
        component.set('v.isLocOpen',false);
        component.set('v.isOppOpen',true);
        component.find('name').set("v.value", component.get("v.sel_opp_name"))
        component.find('close_date').set("v.value", component.get("v.sel_opp_date"))
        component.find('stage').set("v.value", component.get("v.sel_opp_stage"))
        component.find('contact_id').set("v.value", component.get("v.sel_opp_contact"))
        component.find('location').set("v.value", component.get("v.sel_opp_location"))
        component.find('forecaste').set("v.value", component.get("v.sel_opp_cat"))
    },
    handleLocSubmit: function(component, event, helper){
        event.preventDefault();
        component.set('v.showLocSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.locRecordTypeId");
        fields.Stage__c = 'Prospective Parking Location';
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        // console.log(fields)
        component.find('locRecordEditFormId').submit(fields); 
    },
    handleLocSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Parking Location created successfully!",
            "variant": "success"
        });
        component.set('v.isOppOpen',true);
        component.set('v.isLocOpen',false); 
        component.find('name').set("v.value", component.get("v.sel_opp_name"))
        component.find('close_date').set("v.value", component.get("v.sel_opp_date"))
        component.find('stage').set("v.value", component.get("v.sel_opp_stage"))
        component.find('contact_id').set("v.value", component.get("v.sel_opp_contact"))
        component.find('location').set("v.value", newRecordId)
        component.find('forecaste').set("v.value", component.get("v.sel_opp_cat"))
        component.set('v.showLocSpinner',false);
    }, 
    handleLocError: function(component, event, helper){ 
        component.set('v.showLocSpinner',false);
        var errorMessage = event.getParam("detail");
        console.log("Error Message : " + errorMessage);
        // if(errorMessage == 'Use one of these records?'){
        //     component.find('notifLib').showToast({
        //         "title": "Duplicate record detected!",
        //         "variant": "error"
        //     });
        // }
    },
})
({
    init : function(component, event, helper) {
        helper.getRecordTypeId(component,'Site_Information__c', component.get("v.recordType"));
        if(component.get('v.recordId') != undefined){
            //alert(component.get('v.recordId'));    
            component.set("v.showCancelBttn", false);
            helper.getEditLocation(component);
        } else {
            component.set("v.showCancelBttn", true);
        }
    },
    changeTransientPlatform: function(component){
        var transientPlatform = component.find('Transient_Platform').get("v.value");
        var transientSystem = false;
        component.set("v.numberOfRows",1)
        if(transientPlatform == 'Yes'){
            transientSystem = true;
        } 
        // else {
        //     component.set('v.showFlexPassRates', "false");
        // }
        component.set('v.showTransientSystem', transientSystem);
    },
    changeTransientSystem: function(component){
        var transientSystemUsed = component.find('Transient_System_Used').get("v.value");
        var showFlexPassRates = false;
        if (transientSystemUsed.includes('Honk')) {
            showFlexPassRates = true;
        }
        component.set('v.showFlexPass', showFlexPassRates);
    },
    addRow: function(component, event, helper) {
        var dynamicRowsList = component.get("v.dynamicRowsList");
        var rowCount = component.get("v.numberOfRows");
        rowCount = rowCount + 1;
        console.log(rowCount)
        dynamicRowsList.push(rowCount)
        console.log(dynamicRowsList)
        component.set("v.numberOfRows", rowCount);
        component.set("v.dynamicRowsList", dynamicRowsList);
        
    },
    deleteRow: function(component, event, helper) {
        console.log(event.getSource().get("v.value"))
        console.log('==')
        var dynamicRowsList = component.get("v.dynamicRowsList");
        var rowCount = component.get("v.numberOfRows");
        rowCount = rowCount - 1;
        console.log(rowCount)
        dynamicRowsList.pop()
        console.log(dynamicRowsList)
        component.set("v.numberOfRows", rowCount);
        component.set("v.dynamicRowsList", dynamicRowsList);
    },
    changeFlexPass: function(component){
        var flexPass = component.find('Flex_Pass').get("v.value");
        var showFlexPassRates = false;
        if(flexPass == 'Yes'){
            showFlexPassRates = true;
        }
        component.set('v.showFlexPassRates', showFlexPassRates);
    },
    changeIsEnforcement: function(component){
        var Enforced = component.find('Enforced').get("v.value");
        var showEnforcement = false;
        if(Enforced == 'Yes'){
            showEnforcement = true; 
        }
        component.set('v.showEnforcement', showEnforcement);
    },
    changeValidation: function(component){
        var validation = component.find('Validations').get("v.value");
        var showValidationRates = false;
        if(validation == 'Yes'){
            showValidationRates = true; 
        }
        component.set('v.showValidationRates', showValidationRates);
    },
    changeMonthlies: function(component){
        var monthlies = component.find('Monthlies').get("v.value");
        var showMonthlyRates = false;
        if(monthlies == 'Yes'){
            showMonthlyRates = true; 
        }
        component.set('v.showMonthlyRates', showMonthlyRates);
    },
    changeMigrationExisting: function(component){
        var migrationExisting = component.find('Migration_of_exisiting_monthlies').get("v.value");
        var showExistingMonthlies = false;
        if(migrationExisting == 'Yes'){
            showExistingMonthlies = true; 
        }
        component.set('v.showExistingMonthlies', showExistingMonthlies);
    },
    changeInsurance: function(component){
        var insurance = component.find('Insurance').get("v.value");
        console.log('insurance==>'+insurance)
        var showEstimatedAnuallyRevenue = false;
        if(insurance == true){
            showEstimatedAnuallyRevenue = true; 
        }
        component.set('v.showEstimatedAnuallyRevenue', showEstimatedAnuallyRevenue);
    },
    handleBudgetChange: function(component, event, helper){
        var fileInput = event.getSource().get("v.files")[0];
        if (fileInput) {
            component.set('v.showSpinner', true);
            component.set('v.showBttn', false);
            console.log('fileInput==>');
            console.log(fileInput);
            console.log(fileInput.type.split('/')[1]);
            var fileType = fileInput.type.split('/')[1];
            var reader = new FileReader();
            reader.onload = function(e) {
                var fileContents = e.target.result;
                var base64 = 'base64,';
                var dataStart = fileContents.indexOf(base64) + base64.length;
                fileContents = fileContents.substring(dataStart);
                //console.log(fileContents)
                component.set("v.budgetFileContent", fileContents);
                component.set("v.budgetFileName", fileInput.name);
                helper.uploadAttachment(component, 'budget', fileInput.name, fileType, fileContents);
            };
            reader.readAsDataURL(fileInput);
        }
    },
    handleContractChange: function(component, event, helper){
        var fileInput = event.getSource().get("v.files")[0];
        if (fileInput) {
            component.set('v.showSpinner', true);
            component.set('v.showBttn', false);
            console.log('fileInput==>');
            console.log(fileInput);
            console.log(fileInput.type.split('/')[1]);
            var fileType = fileInput.type.split('/')[1];
            var reader = new FileReader();
            reader.onload = function(e) {
                var fileContents = e.target.result;
                var base64 = 'base64,';
                var dataStart = fileContents.indexOf(base64) + base64.length;
                fileContents = fileContents.substring(dataStart);
                //console.log(fileContents)
                component.set("v.contractFileContent", fileContents);
                component.set("v.contractFileName", fileInput.name);
                // helper.uploadAttachment(component, component.get("v.contractFileName"), component.get("v.contractFileContent"));
                helper.uploadAttachment(component, 'contract', fileInput.name, fileType, fileContents);
                // var uploadList = [];
                // uploadList.push({
                //     fileName: fileInput.name,
                //     fileType: 'Contract',
                //     fileContent: fileContents,
                    
                // });
                // var uploadList = {
                //     "fileName": fileInput.name,
                //     "fileType" :'Contract',
                //     "fileContent": fileContents
                // }
                // console.log(uploadList)
                // component.set("v.uploadList", uploadList);
            };
            reader.readAsDataURL(fileInput);
        }
    },
    handlePLDocChange: function(component, event, helper){
        var fileInput = event.getSource().get("v.files")[0];
        if (fileInput) {
            component.set('v.showSpinner', true);
            component.set('v.showBttn', false);
            console.log(fileInput.name);
            var fileType = fileInput.type.split('/')[1];
            var reader = new FileReader();
            reader.onload = function(e) {
                var fileContents = e.target.result;
                var base64 = 'base64,';
                var dataStart = fileContents.indexOf(base64) + base64.length;
                fileContents = fileContents.substring(dataStart);
                //console.log(fileContents)
                component.set("v.docFileContent", fileContents);
                component.set("v.docFileName", fileInput.name);
                // helper.uploadAttachment(component, component.get("v.contractFileName"), component.get("v.contractFileContent"));
                helper.uploadAttachment(component, 'doc', fileInput.name, fileType, fileContents);
                // var uploadList = [];
                // uploadList.push({
                //     fileName: fileInput.name,
                //     fileType: 'Contract',
                //     fileContent: fileContents,
                    
                // });
                // var uploadList = {
                //     "fileName": fileInput.name,
                //     "fileType" :'Contract',
                //     "fileContent": fileContents
                // }
                // console.log(uploadList)
                // component.set("v.uploadList", uploadList);
            };
            reader.readAsDataURL(fileInput);
        }
    },
    handleExistingMonthlies: function(component, event, helper){
        var fileInput = event.getSource().get("v.files")[0];
        if (fileInput) {
            component.set('v.showSpinner', true);
            component.set('v.showBttn', false);
            console.log(fileInput.name);
            var fileType = fileInput.type.split('/')[1];
            var reader = new FileReader();
            reader.onload = function(e) {
                var fileContents = e.target.result;
                var base64 = 'base64,';
                var dataStart = fileContents.indexOf(base64) + base64.length;
                fileContents = fileContents.substring(dataStart);
                //console.log(fileContents)
                component.set("v.monthliesFileContent", fileContents);
                component.set("v.monthliesFileName", fileInput.name);
                helper.uploadAttachment(component, 'monthlies', fileInput.name, fileType, fileContents);
            };
            reader.readAsDataURL(fileInput);
        }
    },
    addCompanyOwner: function(component, event, helper){
        helper.getRecordTypeId(component,'Account',component.get('v.accAsset'));
        component.set("v.accountType",'Asset Owner');
        component.set('v.isAccOpen',true);
    },
    handleLocSubmit: function(component, event, helper){
        event.preventDefault();
        console.log(component.get("v.numberOfRows"))
        console.log(component.get("v.showTransientSystem"))
        var err = false;
        var message = '';
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.locRecordTypeId");
        fields.Stage__c = 'Active Contract';
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        fields.Total_Transient__c = component.get("v.numberOfRows");
        console.log('contractContentId==>'); console.log(component.get("v.contractContentId"));
        if(component.get("v.budgetContentId") != null && component.get("v.budgetContentId") != ''){
            fields.Budget__c = component.get("v.budgetContentId");
        } else {
            err = true;
            message = 'Please upload the Budget document.';
        }
        if(component.get("v.contractContentId") != null && component.get("v.contractContentId") != ''){
            fields.Contract__c = component.get("v.contractContentId");            
        }
        else {
            err = true;
            message = 'Please upload the Contract document.';
        }
        if(component.get("v.docContentId") != null){
            fields.Pl_Documents__c = component.get("v.docContentId");            
        }
        if(component.get("v.monthliesContentId") != null){
            fields.Existing_Monthlies__c = component.get("v.monthliesContentId");            
        }
        console.log(fields)
        console.log('err==>'+err)
        if(err){
            component.find('notifLib').showToast({
                "title": message,
                "variant": "error"});
        }
        else {
            component.set('v.showSpinner',true);
            component.find('locRecordEditFormId').submit(fields); 
        }        
    },
    handleLocSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        console.log('newRecordId==>'+newRecordId)
        var uploadList = [];
        if(component.get("v.budgetContentId") != null && component.get("v.budgetContentId") != component.get('v.existbudgetContentId')){
            uploadList.push(component.get("v.budgetContentId"));
        }
        if(component.get("v.contractContentId") != null && component.get("v.contractContentId") != component.get('v.existcontractContentId')){
            uploadList.push(component.get("v.contractContentId"));
        }
        if(component.get("v.docContentId") != null && component.get("v.docContentId") != component.get('v.existdocContentId')){
            uploadList.push(component.get("v.docContentId"));
        }
        if(component.get("v.monthliesContentId") != null && component.get("v.monthliesContentId") != component.get('v.existmonthliesContentId')){
            uploadList.push(component.get("v.monthliesContentId"));
        }
        console.log('uploadList==>')
        console.log(uploadList)
        if(uploadList.length > 0){
            helper.createContentDocumentLink(component, newRecordId, uploadList);
        } 
        else {
            component.find('notifLib').showToast({
                "title": "Parking Location created successfully!",
                "variant": "success"
            });
            let navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": newRecordId,
                "slideDevName": "Site_Information__c" // Navigates to the record's detail view
            });
            navEvt.fire();
        }
    }, 
    handleLocError: function(component, event, helper){ 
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
    cancelLoc: function(component, event, helper){
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/lightning/n/Power_Parking_Locations"  // Replace with the custom URL or relative path
        });
        urlEvent.fire();
    },

    /** Contact */
    addCon: function(component, event, helper){
        //console.log('click')
        component.set('v.showConSpinner',true);
        var buttonId = event.getSource().getLocalId();
        // console.log("Button clicked: " + buttonId);
        component.set("v.clickedBttn",buttonId);
        if(buttonId == 'asset1' || buttonId == 'asset2'){
            helper.getRecordTypeId(component,'Contact',component.get('v.conAsset'));
            helper.getRecordTypeId(component,'Account',component.get('v.accAsset'));
            var recordType = component.get('v.accAsset');
            component.set("v.accountType",'Asset Contact');
        } 
        else{
            helper.getRecordTypeId(component,'Contact',component.get('v.conProperty'));
            helper.getRecordTypeId(component,'Account',component.get('v.accProperty'));
            var recordType = component.get('v.accProperty');
            component.set("v.accountType",'Property Manager');
        }
        var action = component.get("c.getAccountLists");
        action.setParams({
            devName: recordType
        })
        action.setCallback(this, function(response) {
            var state = response.getState();    
            if (state === "SUCCESS") {
                console.log(response.getReturnValue())
                component.set("v.accountList", response.getReturnValue());
                component.set('v.isContOpen',true);
                component.set('v.showConSpinner',false);
            }    
        });
        $A.enqueueAction(action);
    },
    cancelCon: function(component, event, helper){
        component.set('v.isContOpen',false);
    },
    handleConSubmit: function(component, event, helper){
        event.preventDefault();
        if(component.find('account_id').get("v.value") != 'select'){
            component.set('v.showConSpinner',true);
            const fields = event.getParam('fields');
            fields.RecordTypeId = component.get("v.conRecordTypeId");
            fields.AccountId = component.find('account_id').get("v.value");
            fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
            fields.Tenant_Name__c = component.get("v.tenantName");
            fields.Power_Parking__c = true;
            console.log(fields)
            component.find('contRecordEditFormId').submit(fields);
        } else {
            component.find('notifLib').showToast({
                "title": "Select Account!",
                "variant": "error"
            });
        }                
    },
    handleConSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Contact created successfully!",
            "variant": "success"
        });
        component.set('v.isContOpen',false); 
        var clickedBttn = component.get("v.clickedBttn");
        if(clickedBttn == 'asset1'){
            component.find('Asset_Contact_1').set("v.value", newRecordId)
        }
        else if(clickedBttn == 'asset2'){
            component.find('Asset_Contact_2').set("v.value", newRecordId)
        }
        else if(clickedBttn == 'manager1'){
            component.find('Property_Manager_1').set("v.value", newRecordId)
        }
        else if(clickedBttn == 'manager2'){
            component.find('Property_Manager_2').set("v.value", newRecordId)
        }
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
       // helper.getRecordTypeId(component,'Account','Power_Parking');
        console.log(component.get("v.accountType"));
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
        var accountType = component.get("v.accountType");
        if(accountType != 'Asset Owner'){ 
            component.set('v.isAccOpen',false);
            component.set('v.isContOpen',true);
            component.find('first_name').set("v.value", component.get("v.sel_con_first_name"))
            component.find('last_name').set("v.value", component.get("v.sel_con_last_name"))
            component.find('email').set("v.value", component.get("v.sel_con_email"))
            component.find('phone').set("v.value", component.get("v.sel_con_phone"))
            component.find('account_id').set("v.value", component.get("v.sel_con_account_id"))
        } else {
            component.set('v.isAccOpen',false);
        }        
    },
    handleAccSubmit: function(component, event, helper){
        event.preventDefault();
        component.set('v.showAccSpinner',true);
        const fields = event.getParam('fields');
        fields.RecordTypeId = component.get("v.accRecordTypeId");
        fields.Type_of_Tenant_Data__c = component.get("v.tenantType");
        fields.Tenant_Name__c = component.get("v.tenantName");
        fields.Power_Parking__c = true;
        console.log(fields)
        component.find('accRecordEditFormId').submit(fields); 
    },
    handleAccSuccess: function(component, event, helper){
        var newRecordId = event.getParams().response.id;   
        component.find('notifLib').showToast({
            "title": "Account created successfully!",
            "variant": "success"
        });
        var accountType = component.get("v.accountType");
        if(accountType != 'Asset Owner'){  //Asset Company Owner
            console.log('accountType==>'+accountType);
            if(accountType = 'Asset Contact'){
                recordType = component.get('v.accAsset');
            } else {
                var recordType = component.get('v.accProperty');
            }
            var action = component.get("c.getAccountLists");
            action.setParams({
                devName: recordType
            })
            action.setCallback(this, function(response) {
                var state = response.getState();    
                if (state === "SUCCESS") {
                    console.log(response.getReturnValue())
                    component.set("v.accountList", response.getReturnValue());
                    component.set('v.isContOpen',true);
                    component.set('v.isAccOpen',false); 
                    component.find('first_name').set("v.value", component.get("v.sel_opp_name"))
                    component.find('last_name').set("v.value", component.get("v.sel_opp_date"))
                    component.find('email').set("v.value", component.get("v.sel_con_email"))
                    component.find('phone').set("v.value", component.get("v.sel_con_phone"))
                    component.find('account_id').set("v.value", newRecordId)
                    component.set('v.showAccSpinner',false);
                }    
            });
            $A.enqueueAction(action);            
        } else {
            component.set('v.isAccOpen',false); 
            component.find('Asset_Company_Owner').set("v.value", newRecordId)
            component.set('v.showAccSpinner',false);
        }        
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
    }
})
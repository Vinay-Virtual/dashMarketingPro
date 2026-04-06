({
    getRecordTypeId : function(component, objectApiName, devName) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: objectApiName,
            devName: devName
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log('rec id==>'+response.getReturnValue())
                if(objectApiName == 'Site_Information__c'){
                    component.set("v.locRecordTypeId", response.getReturnValue());    
                } else if(objectApiName == 'Contact'){
                    component.set("v.conRecordTypeId", response.getReturnValue());    
                } else if(objectApiName == 'Account'){
                    component.set("v.accRecordTypeId", response.getReturnValue());  
                }
            }
        });
        $A.enqueueAction(action);
    },
    uploadAttachment: function(component, type, fileName, fileType, base64Data) {
        console.log('helper')
        //console.log(fileName)
        //console.log(base64Data)
        var action = component.get("c.uploadFiles");
        action.setParams({
            fileName: fileName,
            fileType: fileType,
            base64Data: base64Data
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var contentId = response.getReturnValue();
                if(type == 'budget'){
                    component.set("v.budgetContentId", contentId);
                } else if(type == 'contract'){  
                    component.set("v.contractContentId", contentId);
                }
                else if(type == 'doc'){  
                    component.set("v.docContentId", contentId);
                }
                else if(type == 'monthlies'){  
                    component.set("v.monthliesContentId", contentId);
                }
                // var toastEvent = $A.get("e.force:showToast");
                // toastEvent.setParams({
                //     "title": "Success",
                //     "message": "File uploaded successfully."+contentId,
                //     "type": "success"
                // });
                // toastEvent.fire();
                component.set('v.showSpinner', false);
                component.set('v.showBttn', true);
            } else {
                console.log('Error: ' + response.getError());
                if(response.state == 'ERROR'){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error",
                        "message": "Document size is large, upload compressed file",
                        "type": "error"
                    });
                    toastEvent.fire();
                    component.set('v.showSpinner', false);
                    component.set('v.showBttn', true);
                }
            }
        });
        $A.enqueueAction(action);
    },
    getEditLocation: function(component){
        var action = component.get("c.getLocation");
        action.setParams({
            locationId: component.get('v.recordId')
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('results==>')
                console.log(response.getReturnValue())
                for(var key in response.getReturnValue()){
                    var result = response.getReturnValue()[key];
                    console.log('result key==>')
                    console.log(result)
                    console.log('totalTransient==>'+result.totalTransient)
                    if(result.transientPlatform == 'Yes'){
                        component.set('v.showTransientSystem', true);
                        if(result.transientSystemUsed.includes('Honk')){
                            component.set('v.showFlexPass', true);
                        }
                        if(result.totalTransient > 1){
                            
                            var rowCount = component.get("v.numberOfRows");
                            console.log('before rowCount==>'+rowCount);
                            for(var index = 2 ; index <= result.totalTransient; index++) {
                                var dynamicRowsList = component.get("v.dynamicRowsList");
                                console.log('before dynamicRowsList==>'+dynamicRowsList);
                                console.log('index==>'+index);
                                rowCount = rowCount + 1;
                                // console.log(rowCount)
                                dynamicRowsList.push(index)
                                // console.log(dynamicRowsList)
                                
                                component.set("v.dynamicRowsList", dynamicRowsList);
                            }
                            component.set("v.numberOfRows", rowCount);
                            console.log('after rowCount==>'+component.get("v.numberOfRows"))
                            console.log('after dynamicRowsList==>'+component.get("v.dynamicRowsList"))
                        }
                    }
                    
                    if(result.Enforced == 'Yes'){
                        component.set('v.showEnforcement', true);
                    }
                    if(result.flexPass == 'Yes'){
                        component.set('v.showFlexPassRates', true);
                    }
                    if(result.validation == 'Yes'){
                        component.set('v.showValidationRates', true);
                    }
                    if(result.insurance == true){
                        component.set('v.showEstimatedAnuallyRevenue', true);
                    }
                    if(result.monthlies == 'Yes'){
                        component.set('v.showMonthlyRates', true);
                    }
                    if(result.budgetId != ''){
                        console.log('budget==>'+result.budgetId);
                        console.log('budget name==>'+result.budgetName);
                        component.set('v.budgetContentId', result.budgetId);
                        component.set('v.existbudgetContentId', result.budgetId);
                        component.set('v.budgetFileName', result.budgetName);
                    }
                    if(result.contractId != ''){
                        console.log('exist')
                        console.log(result.contractId)
                        component.set('v.contractContentId', result.contractId);
                        component.set('v.existcontractContentId', result.contractId);
                        component.set('v.contractFileName', result.contractName);
                    }
                    if(result.docId != ''){
                        component.set('v.docContentId', result.docId);
                        component.set('v.existdocContentId', result.docId);
                        component.set('v.docFileName', result.docName);
                    }
                    if(result.migrationofexisiting == 'Yes'){
                        component.set('v.showExistingMonthlies', true);
                    }
                    if(result.monthliesId != ''){
                        component.set('v.monthliesContentId', result.monthliesId);
                        component.set('v.existmonthliesContentId', result.monthliesId);
                        component.set('v.monthliesFileName', result.monthliesName);
                    }
                    component.set("v.Asset_Contact_1",'')
                }
            } else if (state === "ERROR") {
                console.log('Error: ' + response.getError());
            }
        })
        $A.enqueueAction(action);
    },
    createContentDocumentLink: function(component, newRecordId, uploadList){
        var action = component.get("c.linkUploadedContent");
        action.setParams({
            recordId: newRecordId,
            contentVersionIds: uploadList
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state==>'+state)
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
        });
        $A.enqueueAction(action);
    },
    uploadAttachment1: function(component, newRecordId, fileName, base64Data) {
        console.log('helper')
        //console.log(fileName)
        //console.log(base64Data)
        var action = component.get("c.uploadFiles");
        action.setParams({
            recordId: newRecordId,
            fileName: fileName,
            base64Data: base64Data
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                // component.set("v.contractContentId", response.getReturnValue());
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success",
                    "message": "File uploaded successfully."+response.getReturnValue(),
                    "type": "success"
                });
                toastEvent.fire();
            } else {
                console.log('Error: ' + response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    uploadFileHelper : function(component, file, fileContents) {
        var action = component.get("c.uploadLists");
        action.setParams({
            fileName: file,
            base64Data: fileContents,
            //contentType: file.type
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('File uploaded successfully');
            } else {
                console.error('Error uploading file: ' + response.getError());
            }
        });

        $A.enqueueAction(action);
    }
})
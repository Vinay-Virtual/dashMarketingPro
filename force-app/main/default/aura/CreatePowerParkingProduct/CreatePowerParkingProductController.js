({
    init : function(component, event, helper) {
        var action = component.get("c.getObjectRecordTypes");
        action.setParams({
            objectApiName: 'Parking_Product__c',
            parkingType: 'Power'
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(response.getReturnValue())
                component.set('v.selectedRecordId',response.getReturnValue()[0].Id) 
                component.set("v.recordTypes", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    onChangeProductType: function(component, event, helper){
        var productTypeId = component.find("product_type").get("v.value");
        var recordTypes = component.get("v.recordTypes");
        var productType = '';
        for(var i=0; i<= recordTypes.length; i++){
            if(recordTypes[i].Id === productTypeId){
                productType = recordTypes[i].DeveloperName;
                component.set("v.selectedRecordType",productType)
                break;
            }
        }
        console.log("lllll==="+productType)
        component.set("v.monthlyType", false);
        component.set("v.transientType", false);
        component.set("v.promoType", false);
        if(productType == 'Power_Monthly_Rate'){
            component.set("v.monthlyType", true);
        }
        else if(productType == 'Power_Transient_Rate'){
            component.set("v.transientType", true);
        }
        else if(productType == 'Power_Promo_Code'){
            component.set("v.promoType", true);
        }
    },
    changeDiscountType: function(component, event, helper){ 
        var discount_type = component.find('discount_type').get("v.value");
        if(discount_type == 'Percent'){
            component.set("v.discountType",'value')
        } else if(discount_type == 'Dollar'){
            component.set("v.discountType",'currency')
        } else {
            component.set("v.discountType",'')
        }
    },
    changeRateType: function(component, event, helper){
        var rate_type = component.find('Rate_Type').get("v.value");
        component.set("v.validBetween",false)
        component.set("v.validFor",false)
        component.set("v.validUntil",false)
        if(rate_type == 'Valid Between'){
            component.set("v.validBetween",true)
        }
        else if(rate_type == 'Valid For'){
            component.set("v.validFor",true)
        }
        else if(rate_type == 'Valid Until'){
            component.set("v.validUntil",true)
        }
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        var err = false;
        var recordType = component.get("v.selectedRecordType");
        if(component.find("product_type").get("v.value") != ''){
            var productTypeId = component.find("product_type").get("v.value");
        } else{
            var productTypeId = component.get('v.selectedRecordId');
        }
        var name = component.find("rate_name").get("v.value");
        if(name == null || name == ''){
            err = true;
            component.find('notifLib').showToast({
                "title": "Enter Rate Name!",
                "variant": "error"
            });
        } 
        /*else if(recordType === 'Power_Monthly_Rate' || recordType === 'Power_Transient_Rate'){
            var price = component.find("Price").get("v.value");
            if(price == null){
                err = true;
                component.find('notifLib').showToast({
                    "title": "Enter Price!",
                    "variant": "error"
                });
            }
        }*/
        if(!err){
            const fields = event.getParam('fields');
            fields.RecordTypeId = productTypeId;
            fields.Parking_Price_Book__c = component.get("v.recordId");
            console.log(fields)
            component.find('recordEditFormId').submit(fields);
        }
    },
    handleSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Product added successfully!",
            "variant": "success"
        });
        var recordId = component.get("v.recordId");
        var editPageUrl = '/lightning/r/Parking_Price_Book__c/'+recordId+'/view'; 
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": editPageUrl
        });
        urlEvent.fire();   
    }
})
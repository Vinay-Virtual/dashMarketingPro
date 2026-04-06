({
    init : function(component, event, helper) {
        var recordId = component.get("v.susbcriptionId");
        var pageType = component.get("v.pageType");
        if(pageType == 'NewProduct'){
            var action = component.get("c.getMonthlySubsList");
            action.setCallback(this, function(response){
                var state = response.getState();
                if(state === 'SUCCESS') {
                    console.log(response.getReturnValue())
                    component.set("v.monSubsList",response.getReturnValue())
                    component.set("v.showSubsList",true)
                }
            })
            $A.enqueueAction(action);
        } else { //Monthly Subscription Page
            helper.priceBookList(component, event, recordId)
            component.set("v.showPriceBookList", true);
        }    
    },
    onChangeMonSubs: function(component, event,helper){
        var monthlyListId = component.find('monthly_list').get("v.value");
        if(monthlyListId != 'select'){
            component.set("v.showPriceBookList", true);
            helper.priceBookList(component, event, monthlyListId)
        } else {
            component.set("v.showPriceBookList", false);
        }
    },
    onChangePriceBook: function(component, event,helper){
        var priceBookId = component.find('price_book').get("v.value");
        if(priceBookId != 'select'){
            component.set("v.showProductList", true);
            component.set("v.showPromoList", true);
            var action = component.get("c.getProductList");
            action.setParams({priceBookId:priceBookId});
            action.setCallback(this, function(response){
                var state = response.getState();
                if(state === 'SUCCESS') {
                    //component.set("v.priceBookList",response.getReturnValue())
                    var result = response.getReturnValue();
                    console.log(result)
                    var monthlyList = [];
                    var monthlyData = result.monthlyData;
                    for (const productId in monthlyData) {
                        var pickListData = {};
                        var proId = (productId).split('==');
                        pickListData.label = monthlyData[productId];
                        pickListData.value = proId[0] +'=='+ proId[1];
                        monthlyList.push(pickListData);
                    }
                    component.set("v.monthlyList",monthlyList)
                    var promoList = [];
                    var promoData = result.promoData;
                    for (const productId in promoData) {
                        var pickListData = {};
                        pickListData.label = promoData[productId];
                        pickListData.value = productId;
                        promoList.push(pickListData);
                    }
                    component.set("v.promoList",promoList)
                }
            })
            $A.enqueueAction(action);       
        }
        else {
            component.set("v.showProductList", false);
            component.set("v.showPromoList", false);
        }
    },
    onChangeProduct: function(component, event, helper){
        var monthlyRate = component.find("monthly_rate").get("v.value");
        var price = 0;
        if(monthlyRate != 'select'){
            price = monthlyRate.split('==')[1];
        }
        component.find("rate").set("v.value",price);
    },
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        var error = false;
        var monthlyListId = '';
        var pageType = component.get("v.pageType");
        if(pageType == 'NewProduct'){ 
            monthlyListId = component.find('monthly_list').get("v.value");
            if(monthlyListId == 'select'){
                error = true;
                component.find('notifLib').showToast({
                    "title": "Please select Monthly Subscription",
                    "variant": "error"
                });
            } 
        } else {
            monthlyListId = component.get("v.susbcriptionId");
        }
        if(monthlyListId != 'select' && monthlyListId != ''){
            var priceBookId = component.find("price_book").get("v.value");
            if(priceBookId == 'select'){
                error = true;
                component.find('notifLib').showToast({
                    "title": "Please select Price Book",
                    "variant": "error"
                });
            }
            else {
                var monthlyRate = component.find("monthly_rate").get("v.value");
                if(monthlyRate == 'select'){
                    error = true
                    component.find('notifLib').showToast({
                        "title": "Please select Product",
                        "variant": "error"
                    });
                } else {
                    var promoCode = component.find("promo_code").get("v.value");
                    var name = component.find("name").get("v.value");
                    var quantity = component.find("quantity").get("v.value");
                    var rate = component.find("rate").get("v.value");
                    if(name == '' || name == null){
                        error = true
                        component.find('notifLib').showToast({
                            "title": "Enter Name",
                            "variant": "error"
                        });
                    }
                    else if(quantity == '' || quantity == null){
                        error = true
                        component.find('notifLib').showToast({
                            "title": "Enter Quantity",
                            "variant": "error"
                        });
                    }
                    else if(rate == '' || rate == null){
                        error = true
                        component.find('notifLib').showToast({
                            "title": "Enter Rate",
                            "variant": "error"
                        });
                    }
                }
                
            }
        }
        if(error == false){
            const fields = event.getParam('fields');
            fields.Parking_Monthly_Subscription__c = monthlyListId;
            fields.Parking_Price_Book__c = priceBookId;
            fields.Monthly_Rate__c = monthlyRate.split('==')[0];
            //fields.Price_Per_Product__c = 4;
            if(promoCode != 'select'){
                fields.Promo_Code__c = promoCode;
            }
            console.log(fields)
            component.find('recordEditFormId').submit(fields);
        }
    },
    handleSuccess: function(component, event, helper){
        component.find('notifLib').showToast({
            "title": "Product added successfully!",
            "variant": "success"
        });
        var recordId = component.get("v.susbcriptionId");
        var pageType = component.get("v.pageType");
        if(pageType == 'NewProduct'){ 
            //window.location.reload()
            var editPageUrl = '/lightning/o/Monthly_Subscription_Component__c/list';
        } else {
            var editPageUrl = '/lightning/r/Parking_Monthly_Subscription__c/'+recordId+'/view';        
        }
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": editPageUrl
        });
        urlEvent.fire();
        
        
    }
})
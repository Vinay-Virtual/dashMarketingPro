({
    priceBookList : function(component, event, subsId) {
        var action = component.get("c.getPriceBookList");
        action.setParams({recordId:subsId});
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === 'SUCCESS') {
                component.set("v.priceBookList",response.getReturnValue())
            }
        })
        $A.enqueueAction(action);
    }   
})
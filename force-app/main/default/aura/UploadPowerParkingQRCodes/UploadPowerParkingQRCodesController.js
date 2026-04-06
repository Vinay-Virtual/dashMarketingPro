({
    onLoad: function(component,event, helper){
        var action = component.get("c.getExistingQrScan");
        action.setCallback(this, function(response){
            var status=response.getState();
            if(status === "SUCCESS"){ 
                var data = response.getReturnValue();
                //console.log(data);
                component.set("v.existingScan", data);
            } 
        });
        $A.enqueueAction(action);
    },
    uploadCsv: function(component, event, helper){
        component.set('v.loaded', true);
        var fileInput = component.find("file").getElement();
        //console.log("fileInput==>",fileInput);
        var file = fileInput.files[0];
        // console.log(file); 
        if(file != undefined){
            if (file.type == 'text/csv') {
               //console.log("File");
                var reader = new FileReader();
                reader.readAsText(file, "UTF-8");
                reader.onload = function (evt) {
                    //console.log("EVT FN");
                    var csv = evt.target.result;
                    //console.log('@@@ csv file contains'+ csv);
                    var result;
                    var result = helper.CSV2JSON(component,csv);
                    //console.log('@@@ result = ' , result.length);
                    if(result.length > 0){
                        helper.uploadCSV(component,result);
                    } else {
                        component.set('v.loaded', false);
                        component.find('notifLib').showToast({
                           "title": "CSV not related to CSV Type or data already exist!",
                           "variant": "error"
                        });
                    }
                    // console.log('@@@ Result = '+JSON.parse(result));
                }
            } else {
                component.set('v.loaded', false);
                component.find('notifLib').showToast({
                   "title": "Only CSV file allowed.",
                   "variant": "error"
                });
            }
        } else {
           component.set('v.loaded', false);
           component.find('notifLib').showToast({
               "title": "Select CSV file.",
               "variant": "error"
           });
        }
    },
})
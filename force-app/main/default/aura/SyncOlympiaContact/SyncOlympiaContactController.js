({
	 uploadCsv: function(component, event, helper){
        var csvType = component.find("csv_type").get("v.value");
        //console.log(csvType)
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
                    if(csvType == 'active'){
                        var result = helper.CSV2JSONActiveAccounts(component,csv);
                    } else if(csvType == 'past'){
                        var result = helper.CSV2JSONPastAccounts(component,csv);
                    } else {
                        var result = helper.CSV2JSONInvoice(component,csv);
                    }
                    console.log('@@@ result = ' , result.length);
                    if(result.length > 0){
                        helper.uploadCSV(component,result,csvType);
                    } else {
                        component.set('v.loaded', false);
                        component.find('notifLib').showToast({
                            "title": "CSV not related to CSV Type",
                            "variant": "error"
                        });
                    }
                    //console.log('@@@ Result = '+JSON.parse(result));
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
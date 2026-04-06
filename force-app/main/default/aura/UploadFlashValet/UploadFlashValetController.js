({
    doInit: function(component, event, helper){
        helper.getParkingLocation(component);
    },
    uploadCsv: function(component, event, helper){
       var csvType = component.find("csv_type").get("v.value");
       var csvLocation = component.find("csv_location").get("v.value");
       console.log(csvType+'==='+csvLocation)
       if(csvLocation != 'select'){
            var selectedlocationId = csvLocation.split("==")[0]
            var selectedInvoiceLocation = csvLocation.split("==")[1]
            var selectedAccountLocation = csvLocation.split("==")[2]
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
                        if(csvType == 'invoice'){
                            var result = helper.CSV2JSONInvoice(component,csv,selectedlocationId,selectedInvoiceLocation);
                        }
                        else if(csvType == 'accountActive'){
                            var result = helper.CSV2JSONActiveAccounts(component,csv,selectedAccountLocation);
                        }
                        else if(csvType == 'accountClosed'){
                            var result = helper.CSV2JSONClosedAccounts(component,csv,selectedAccountLocation);
                        }
                        console.log('@@@ results = ' , result.length);
                        //console.log(result)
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
        } else {
            component.set('v.loaded', false);
            component.find('notifLib').showToast({
                "title": "Select Parking Location.",
                "variant": "error"
            });
        }
   },
})
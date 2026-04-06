({
    CSV2JSON: function(component, csv){
        var  existingScan = component.get("v.existingScan");
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var headers = arr[0].split(',');
        console.log(headers.length);
        if(headers.length == 18){
            for(var i = 1; i < arr.length; i++) {
                // console.log(arr[i].split(',"'))
                // var data = arr[i].replaceAll(", "," ").split(',"');
                var data = arr[i].replaceAll(", ","**").split(',');
                var obj = {};
                var scanId= data[0].trim().replaceAll("\"","");
                if(existingScan.indexOf(scanId) == -1) {
                    var timeStamp= data[1].trim().replaceAll("\"","");
                    var userId= data[2].trim().replaceAll("\"","");
                    var productId = data[3].trim().replaceAll("\"","");
                    var productName =data[4].trim().replaceAll("\"","");
                    var productUrl =data[5].trim().replaceAll("\"",""); //Qr Code
                    var organizationId =data[6].trim().replaceAll("\"","");
                    var organizationName =data[7].trim().replaceAll("\"","");
                    var userAgent =data[8].trim().replaceAll("**",", ").replaceAll("\"","");
                    var ipAddress =data[9].trim().replaceAll("\"","");
                    var labels =data[10].trim().replaceAll("\"",""); //Location
                    var city =data[12].trim().replaceAll("\"","");
                    var postalCode =data[13].trim().replaceAll("\"","");
                    var state =data[14].trim().replaceAll("\"","");
                    var country =data[15].trim().replaceAll("\"","");
                    var latitude =data[16].trim().replaceAll("\"","");
                    var longitude = data[17].trim().replaceAll("\"","");
                    obj = {scanId,timeStamp,userId,productId,productName,productUrl,organizationId,organizationName,userAgent,ipAddress,labels,city ,postalCode,state,country,latitude,longitude};
                    // console.log(obj)
                    arrayWithData.push(obj);
                }
                 
            }
        }
        console.log('past arrayWithPastData==>');
        console.log(arrayWithData)
        return arrayWithData;
    },
    uploadCSV: function(component, arrayWithData) {
        console.log('upload Csv');
        var action = component.get("c.uploadQRScan");
        var jsonProduct = JSON.stringify(Object.assign({}, arrayWithData));
        //console.log(jsonProduct)
        action.setParams({
            "strfromlex" : jsonProduct
        });
        action.setCallback(this,function(response){
            var status=response.getState();
            if(status === "SUCCESS"){
                // var data = response.getReturnValue();
                component.set('v.loaded', false);
                component.find('notifLib').showToast({
                    "title": "CSV uploaded successfully.",
                    "variant": "success"
                });
                $A.get('e.force:refreshView').fire()
            } else {
                component.set('v.loaded', false);
                component.find('notifLib').showToast({
                    "title": "Something went wrong.",
                    "variant": "error"
                });
            }
        })
        $A.enqueueAction(action);
    },
})
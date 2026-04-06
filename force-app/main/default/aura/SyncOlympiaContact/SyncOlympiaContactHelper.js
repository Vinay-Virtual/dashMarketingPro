({
    CSV2JSONActiveAccounts: function(component, csv){
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var headers = arr[0].split(',');
        console.log(headers.length)
        var addressIndex, nameIndex, phoneIndex, emailIndex, startIndex, endIndex, methodIndex;
        if(headers.length == 9){
            //console.log('length')
            for(var j = 0;j< headers.length;j++){
                var headerName = (headers[j]).split('/').join('-');
                headerName = headerName.replaceAll("\"","");
                //console.log(headerName +'==='+j)
                switch(headerName){
                    case 'Lot Address':
                        addressIndex = j;
                        break;
                    case 'Name':
                        nameIndex = j;
                        break;
                    case 'Phone':
                        phoneIndex = j;
                        break;
                    case 'Email':
                        emailIndex = j;
                        break;
                    case 'Start':
                        startIndex = j;
                        break;
                    case 'End':
                        endIndex = j;
                        break;
                    case 'Method':
                        methodIndex = j;
                        break;
                }
            }
            for(var i = 1; i < arr.length; i++) {
                // console.log(arr[i].replaceAll(", "," "))
                var data = arr[i].replaceAll(", "," ").split(',');
                var obj = {};
                var endDate= data[endIndex].trim().replaceAll("\"","");
                // console.log('endDate==>'+endDate)
                var year = endDate.split('-')[0];
                // console.log('year==>'+year)
                if(year >= '2023' || endDate == 'No End Date'){
                    //console.log(data)
                    console.log(year)
                    var address= data[addressIndex].trim().replaceAll("\"","");
                    var name= data[nameIndex].trim().replaceAll("\"","");
                    var phone = '';
                    if(data[phoneIndex]){
                        var phone= data[phoneIndex].trim().replaceAll("\"","");
                    }
                    var email= data[emailIndex].trim().replaceAll("\"","");
                    var startDate= data[startIndex].trim().replaceAll("\"","");
                    var method= data[methodIndex].trim().replaceAll("\"","");
                    obj = {address,name,phone,email,startDate,endDate,method};
                    arrayWithData.push(obj); 
                }
            }
        }
        console.log('arrayWithData==>');
        console.log(arrayWithData)
        return arrayWithData;
    },
    CSV2JSONPastAccounts: function (component,csv) {
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var headers = arr[0].split(',');
        console.log(headers.length)
        if(headers.length == 8){
            //console.log(headers)
            var addressIndex, nameIndex, phoneIndex, startIndex, endIndex, statusIndex;
            for(var j = 0;j< headers.length;j++){
                var headerName = (headers[j]).split('/').join('-');
                //console.log(headerName +'==='+j)
                switch(headerName){
                    case 'Lot Address':
                        addressIndex = j;
                        break;
                    case 'Name':
                        nameIndex = j;
                        break;
                    case 'Phone':
                        phoneIndex = j;
                        break;
                    case 'Start':
                        startIndex = j;
                        break;
                    case 'End':
                        endIndex = j;
                        break;
                    case 'Status':
                        statusIndex = j;
                        break;
                }
            }
            console.log('arr=>')
            for(var i = 1; i < arr.length; i++) {
                var data = arr[i].replaceAll(", "," ").split(',');
                console.log(data)
                var obj = {};
                var endDate= data[5].trim().replaceAll("\"","");
                var year = endDate.split('-')[0];
                if(year >= '2023' || endDate == 'No End Date'){
                    var address= data[1].trim().replaceAll("\"","");
                    var name= data[2].trim().replaceAll("\"","");
                    // console.log(name)
                    var phone = '';
                    if(data[3]){
                        var phone= data[3].trim().replaceAll("\"","");
                    }
                    var startDate= data[4].trim().replaceAll("\"","");
                    var status= data[5].trim().replaceAll("\"","");
                    obj = {address,name,phone,startDate,endDate,status};
                    arrayWithData.push(obj); 
                }
            }
        }
        console.log('past arrayWithPastData==>');
        console.log(arrayWithData)
        return arrayWithData;
    },
    CSV2JSONInvoice: function(component, csv){
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        //console.log(arr);
        //console.log(arr[0]);
        var headers = arr[0].split(',');
        console.log(headers);
        //console.log(headers.length)
        if(headers.length == 14){
            for(var i = 1; i < arr.length; i++) {
                //console.log(arr[i].split(',"'))
                var data = arr[i].replaceAll(", "," ").split(',"');
                var obj = {};
                var address= data[1].trim().replaceAll("\"","");
                var status= data[2].trim().replaceAll("\"","");
                var invoiceId= data[3].trim().replaceAll("\"","");
                var name = data[4].trim().replaceAll("\"","");
                var paid =data[5].trim().replaceAll("\"","");
                var balance =data[6].trim().replaceAll("\"","");
                var totalDue =data[7].trim().replaceAll("\"","");
                var tax =data[8].trim().replaceAll("\"","");
                var processing =data[9].trim().replaceAll("\"","");
                var net =data[10].trim().replaceAll("\"","");
                var dateSent =data[11].trim().replaceAll("\"","");
                var dateDue =data[12].trim().replaceAll("\"","");
                var datePaid =data[13].trim().replaceAll("\"","");
                obj = {address,status,invoiceId,name,paid,balance,totalDue,tax,processing,net,dateSent,dateDue,datePaid};
                // console.log(obj)
                arrayWithData.push(obj); 
            }
        }
        console.log('past arrayWithPastData==>');
        console.log(arrayWithData)
        return arrayWithData;
    },
    uploadCSV: function(component, arrayWithData,csvType) {
        console.log('upload Csv',csvType);
        if(csvType == 'active'){
            var action = component.get("c.uploadActiveAccountCSV");
        } else if(csvType == 'past'){
            console.log('upload');
            var action = component.get("c.uploadPastAccountCSV");
        } else {
            console.log('invoice');
            var action = component.get("c.uploadInvoiceCSV");
        }
        var jsonProduct = JSON.stringify(Object.assign({}, arrayWithData));
        action.setParams({
            "strfromlex" : jsonProduct,
            "csvType" :csvType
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
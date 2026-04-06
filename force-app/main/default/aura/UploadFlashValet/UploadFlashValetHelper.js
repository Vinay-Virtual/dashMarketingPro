({
    getParkingLocation: function(component){
        console.log('locations');
        var locationName = ['1676 International Drive','2116 Market St. Lot','3001 JFK Blvd','405 Colorado Garage','618 Market St Garage', 'Cira Centre South Garage','Commerce Square Garage','Schuylkill Yards West Tower','Three Logan Square']
        var invoicelocations = ['Brandywine 1676 International','Brandywine 2116 Market St','Brandywine Realty Trust 3001 JFK','Brandywine Realty Trust 405 Colorado','Brandywine 618 Market St','Brandywine Realty Trust Cira Centre South Garage','Brandywine One Commerce Square','Brandywine Schuylkill Yards West Tower','Brandywine Three Logan Square']
        var accountlocations = ['1676 International','Brandywine 2116 Market Street','3001 JFK','405 Colorado','618 Market St','Cira Centre South Garage','One Commerce Square','Schuylkill Yards West Tower','Three Logan Square']
        var jsonProduct = JSON.stringify(Object.assign({}, locationName));
        console.log(jsonProduct)
        var action = component.get("c.getLocationList");
        action.setParams({"locationName":jsonProduct});
        action.setCallback(this,function(response){
            var status=response.getState();
            if(status === "SUCCESS"){
                //console.log(response.getReturnValue())
                var locationList = response.getReturnValue();
                locationList.forEach(function(record, index) {
                    //console.log(record)
                    record.invoicelocations = invoicelocations[index];
                    record.accountlocations = accountlocations[index];
                    //console.log(invoicelocations[index])
                })
                console.log('final==>');
                console.log(locationList)
                component.set("v.locationsList", locationList)
            }
        })
        $A.enqueueAction(action);
    },
    CSV2JSONInvoice: function(component, csv,selectedlocationId,selectedFlashlocation){
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var locationName = arr[0].split(',')[0];
        locationName = locationName.replaceAll("\"","");
        //console.log('locationName==>');
        console.log(locationName +'=='+ selectedFlashlocation)
        var headers = arr[2].split(',');
        var locationIndex, accountIndex, custIndex, eventIndex, statusIndex, endIndex, totalIndex, invoiceDateIndex;
        if(headers.length == 16 && locationName == selectedFlashlocation){
        // if(headers.length >= 16){
            //console.log('length')
            for(var j = 0;j< headers.length;j++){
                // console.log('headers j ==>'+headers[j])
                var headerName = (headers[j]).split('/').join('-');
                // console.log('headerName ==>'+headerName)
                headerName = headerName.replaceAll("\"","");
                //console.log(headerName +'==='+j)
                switch(headerName){
                    case 'Location':
                        locationIndex = j;
                        break;
                    case 'Account #':
                        accountIndex = j;
                        break;
                    case 'Customer':
                        custIndex = j;
                        break;
                    case 'Package':
                        eventIndex = j;
                        break;
                    case 'Status':
                        statusIndex = j;
                        break;
                    case 'Paid Thru':
                        endIndex = j;
                        break;
                    case 'Total':
                        totalIndex = j;
                        break;
                    case 'Invoice Date':
                        invoiceDateIndex = j;
                        break;
                }
            }
            //console.log(locationIndex+'=='+ accountIndex+'=='+ custIndex+'=='+ eventIndex+'=='+ statusIndex +'=='+ endIndex+'=='+ totalIndex)
            console.log('arr length==>'+arr.length)
            for(var i = 3; i < arr.length - 2; i++) {
                // console.log(arr[i].replaceAll(", "," ").split(','))
                var data = arr[i].replaceAll(", "," ").split(',');
                var obj = {};
                var location= selectedlocationId;//data[locationIndex].trim().replaceAll("\"","");
                var accountNumber= data[accountIndex].trim().replaceAll("\"","");
                var contact= data[custIndex].trim().replaceAll("\"","");
                var event= data[eventIndex].trim().replaceAll("\"","");
                var status= data[statusIndex].trim().replaceAll("\"","");
                var endDate= data[endIndex].trim().replaceAll("\"","");
                var total= data[totalIndex].trim().replaceAll("\"","");
                var invoiceDate= data[invoiceDateIndex].trim().replaceAll("\"","");
                console.log(i+'==='+invoiceDate)
                obj = {location,accountNumber,contact,event,status,endDate,total,invoiceDate};
                arrayWithData.push(obj); 
                
            }
        }
        //console.log('arrayWithData==>');
        //console.log(arrayWithData)
        return arrayWithData;
    },
    CSV2JSONActiveAccounts: function(component, csv,selectedAccountlocation){
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var locationName = arr[0].split(',')[0];
        locationName = locationName.replaceAll("\"","");
        //console.log('locationName==>');
        console.log(locationName +'<===>'+ selectedAccountlocation)
        var csvType = arr[1].split(',')[0];
        csvType = csvType.replaceAll("\"","");
        var headers = arr[2].split(',');
        var accountIndex, custIndex, mobileIndex, emailIndex;
        console.log('header length==>'+headers.length)
        if(headers.length == 15 && locationName == selectedAccountlocation && csvType == 'Monthly Parking Account List'){
        //if(headers.length == 15){
            console.log('length')
            for(var j = 0;j< headers.length;j++){
                // console.log('headers j ==>'+headers[j])
                var headerName = (headers[j]).split('/').join('-');
                // console.log('headerName ==>'+headerName)
                headerName = headerName.replaceAll("\"","");
                //console.log(headerName +'==='+j)
                switch(headerName){
                    case 'Account #':
                        accountIndex = j;
                        break;
                    case 'Customer Name':
                        custIndex = j;
                        break;
                    case 'Mobile Number':
                        mobileIndex = j;
                        break;
                    case 'Email Address':
                        emailIndex = j;
                        break;
                }
            }
            //console.log(accountIndex+'=='+ custIndex+'=='+ mobileIndex+'=='+ emailIndex)
            //console.log('arr length==>'+arr.length)
            for(var i = 3; i < arr.length - 2; i++) {
                console.log('loop==>'+i);
                //console.log(arr[i].replaceAll(", "," ").split(','))
                var data = arr[i].replaceAll(", "," ").split(',');
                var obj = {};
                var accNumber= data[accountIndex].trim().replaceAll("\"","");
                //console.log('accNumber==>'+accNumber)
                var contactName= data[custIndex].trim().replaceAll("\"","");
                var mobile= data[mobileIndex].trim().replaceAll("\"","");
                var email= data[emailIndex].trim().replaceAll("\"","");
                console.log(contactName)
                if(contactName != 'Total Accounts:'){
                    if(contactName != 'Customer Name'){
                        console.log('contactName==>'+contactName)
                        obj = {accNumber,contactName,mobile,email};
                        console.log(obj)
                        arrayWithData.push(obj); 
                    } else {
                        console.log('continue');
                        continue;
                    }
                } else {
                    console.log('break');
                    break;
                }
            }
        }
        //console.log('arrayWithData==>');
        //console.log(arrayWithData)
        return arrayWithData;
    },     
    CSV2JSONClosedAccounts: function(component, csv,selectedAccountlocation){
        console.log('closed');
        var arr = []; 
        arr =  csv.split('\n');
        arr.pop();
        var arrayWithData = [];
        var locationName = arr[0].split(',')[0];
        locationName = locationName.replaceAll("\"","");
        //console.log(arr);
        var csvType = arr[1].split(',')[0];
        csvType = csvType.replaceAll("\"","");
        //console.log(csvType);
        //console.log('locationName==>');
        console.log(locationName +'<===>'+ selectedAccountlocation)
        var headers = arr[2].split(',');
        var accountIndex, custIndex, mobileIndex, emailIndex;
        //console.log('header length==>'+headers.length)
        if(headers.length == 15 && locationName == selectedAccountlocation && csvType == 'Monthly Parking Closed Account List'){
        //if(headers.length == 15){
            //console.log('length')
            for(var j = 0;j< headers.length;j++){
                // console.log('headers j ==>'+headers[j])
                var headerName = (headers[j]).split('/').join('-');
                // console.log('headerName ==>'+headerName)
                headerName = headerName.replaceAll("\"","");
                //console.log(headerName +'==='+j)
                switch(headerName){
                    case 'Account #':
                        accountIndex = j;
                        break;
                    case 'Customer Name':
                        custIndex = j;
                        break;
                    case 'Mobile Number':
                        mobileIndex = j;
                        break;
                    case 'Email Address':
                        emailIndex = j;
                        break;
                }
            }
            //console.log(accountIndex+'=='+ custIndex+'=='+ mobileIndex+'=='+ emailIndex)
            //console.log('arr length==>'+arr.length)
            for(var i = 3; i < arr.length - 2; i++) {
                //console.log('loop==>'+i);
                //console.log(arr[i].replaceAll(", "," ").split(','))
                var data = arr[i].replaceAll(", "," ").split(',');
                var obj = {};
                var accNumber= data[accountIndex].trim().replaceAll("\"","");
                //console.log('accNumber==>'+accNumber)
                var contactName= data[custIndex].trim().replaceAll("\"","");
                var mobile= data[mobileIndex].trim().replaceAll("\"","");
                var email= data[emailIndex].trim().replaceAll("\"","");
                //console.log(contactName)
                if(contactName != 'Total Closed Accounts:'){
                    if(contactName != 'Customer Name'){
                        //console.log('contactName==>'+contactName)
                        obj = {accNumber,contactName,mobile,email};
                        //console.log(obj)
                        arrayWithData.push(obj); 
                    } else {
                        //console.log('continue');
                        continue;
                    }
                } else {
                    //console.log('break');
                    break;
                }
            }
        }
        //console.log('arrayWithData==>');
        //console.log(arrayWithData)
        return arrayWithData;
    }, 
    uploadCSV: function(component, arrayWithData,csvType) {
        console.log('upload Csv:',csvType);
        if(csvType == 'invoice'){
            var action = component.get("c.uploadInvoiceCSV");
        }
        else if(csvType == 'accountActive' || csvType == 'accountClosed'){
            console.log('account');
            var action = component.get("c.uploadAccountCsv");
        } 
        var jsonProduct = JSON.stringify(Object.assign({}, arrayWithData));
        //console.log('jsonProduct==>')
        //console.log(jsonProduct)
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
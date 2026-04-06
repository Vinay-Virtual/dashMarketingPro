public  class UploadPowerParkingController {

    @AuraEnabled
    public static List<String> getExistingQrScan(){
        List<String> qrScans = new List<String>();
        List<QR_Scan__c> getQrScans = [SELECT Name FROM QR_Scan__c];
        for(QR_Scan__c qrs:getQrScans){
            qrScans.add(qrs.Name);
        }
        return qrScans;
    }

    @AuraEnabled
    public static Map<String, String> uploadQRScan(String strfromlex) {
        Map<String, String> resultMap = new Map<String, String>();
        Map<String, Id> qrCode = getProductDetails();
        Map<String, Id> parkingLocation = getParkingLocation();
        Map<String, Object> qrScans = (Map<String,Object>)JSON.deserializeUntyped(strfromlex);
        List<QR_Scan__c> qrScanToInsert = new List<QR_Scan__c>();
        for (String thiskey:qrScans.keySet()) {
            //system.debug('thiskey');
            Map<String,Object> getCSVData = (Map<String,Object>)qrScans.get(thiskey);
            system.debug('getCSVData==>'+getCSVData);
            String qrCodeId = qrCode.get((String)getCSVData.get('productName'));
            String locationId = parkingLocation.get((String)getCSVData.get('labels'));
            if(qrCodeId != null){
                QR_Scan__c qrScan = new QR_Scan__c();
                qrScan.Name = (String)getCSVData.get('scanId');
                qrScan.Scan_Time__c = convertDateTime((String)getCSVData.get('timeStamp'));
                qrScan.User_Id__c = (String)getCSVData.get('userId');
                qrScan.Product_Id__c = (String)getCSVData.get('productId');
                qrScan.QR_Code__c = qrCodeId;
                qrScan.Product_URL__c = (String)getCSVData.get('productUrl');
                qrScan.Type_of_Tenant_Data__c = 'Parking';
                qrScan.Tenant_Name__c = (String)getCSVData.get('organizationName');
                qrScan.User_Agent__c = (String)getCSVData.get('userAgent');
                qrScan.IP_Address__c = (String)getCSVData.get('ipAddress');
                if(locationId != null){
                    qrScan.Parking_Location__c = locationId;
                }
                qrScan.City__c = checkNull((String)getCSVData.get('city'));
                qrScan.Postal_Code__c = checkNull((String)getCSVData.get('postalCode'));
                qrScan.State__c = checkNull((String)getCSVData.get('state'));
                qrScan.Country__c = checkNull((String)getCSVData.get('country'));
                // qrScan.Latitude__Latitude__s = decimal.valueOf((String)getCSVData.get('latitude'));
                // qrScan.Longitude__Latitude__s = decimal.valueOf((String)getCSVData.get('longitude'));
                qrScanToInsert.add(qrScan);
            }
            
        }
        if(qrScanToInsert.size()>0){
            INSERT qrScanToInsert;
        }
        resultMap.put('status', 'success');
        return resultMap;
    }

    private static DateTime convertDateTime(String timestamp){
        return (DateTime)Json.deserialize('"'+timestamp+'"', DateTime.class);
    }

    private static Map<String, Id> getParkingLocation(){
        Map<String, Id> parkingLocations = new Map<String, Id>();
        List<Site_Information__c> getParkingLocation = [SELECT Id, Name FROM Site_Information__c WHERE Tenant_Name__c = 'Power Parking'];
        for(Site_Information__c parking: getParkingLocation){
            parkingLocations.put(parking.Name, parking.Id);
        }
        return parkingLocations;
    }

    //Qr Code 
    private static Map<String, Id> getProductDetails(){
        Map<String, Id> qrCodes = new Map<String, Id>();
        List<QR_Code__c> getQrCodes = [SELECT Id,Name FROM QR_Code__c];
        for(QR_Code__c qr: getQrCodes){
            qrCodes.put(qr.Name, qr.Id);
        }
        return qrCodes;
    }

    private static String checkNull(String val){
        String value = '';
        if(val != 'null'){
            value = val;
        }
        return value;
    }
}
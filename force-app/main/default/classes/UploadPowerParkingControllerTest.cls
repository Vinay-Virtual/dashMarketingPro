@isTest
public class UploadPowerParkingControllerTest {
    @testSetup
    static void setup() { 
        Site_Information__c si = new Site_Information__c();
        si.Name = 'Test Parking';
        si.Tenant_Name__c = 'Power Parking';
        si.Type_of_Tenant_Data__c = 'Parking';
        si.Stage__c = 'Active Contract';
        INSERT si;

        QR_Code__c qc = new QR_Code__c();
        qc.Name = 'Test QR Code';
        qc.Product_URL__c = 'test.com';
        qc.Parking_Location__c = si.Id;
        qc.Type_of_Tenant_Data__c = 'Parking';
        qc.Tenant_Name__c = 'Power Parking';
        qc.QR_Id__c = '2596232';
        INSERT qc;

        DateTime now = DateTime.now();
        QR_Scan__c qs = new QR_Scan__c();
        qs.Name = '1701064841oxg7or_1701064841989';
        qs.Scan_Time__c = now;
        qs.User_Id__c = '1701064841oxg7or';
        qs.Type_of_Tenant_Data__c = 'Parking';
        qs.Tenant_Name__c = 'Power Parking';
        qs.Product_URL__c = 'https://qr.tapnscan.me/9J4y1h';
        qs.Parking_Location__c = si.Id;
        qs.QR_Code__c = qc.Id;
        qs.City__c = 'Charlotte';
        qs.State__c = 'North Carolina';
        qs.Country__c = 'United States';
        qs.City__c = 'Charlotte';
        INSERT qs;
    }

    @isTest
    static void getParkingTest() {
        String scanJson = '{"0":{"scanId":"1701064841oxg7or_1701064841989","timeStamp":"2023-11-27T06:00:41.989000","userId":"1701064841oxg7or","productId":"1895979","productName":"Test QR Code","productUrl":"https://qr.tapnscan.me/9J4y1h","organizationId":"293741","organizationName":"Power Parking","userAgent":"Mozilla/5.0 (iPhone; CPU iPhone OS 16_6_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1","ipAddress":"174.238.97.0","labels":"Test Parking","city":"Charlotte","postalCode":"28202","state":"North Carolina","country":"United States","latitude":"35.2316017150879","longitude":"-80.8427963256836"},"1":{"scanId":"1693999439q1kdrx_1701080435007","timeStamp":"2023-11-27T10:20:35.007000","userId":"1693999439q1kdrx","productId":"1895968","productName":"Station Lot - NE","productUrl":"https://qr.tapnscan.me/BlzN9Q","organizationId":"293741","organizationName":"Power Parking","userAgent":"Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Mobile Safari/537.36","ipAddress":"162.120.144.0","labels":"Station Lot","city":"Charlotte","postalCode":"null","state":"North Carolina","country":"United States","latitude":"35.2270889282227","longitude":"-80.843132019043"}}';

        Test.startTest();
            UploadPowerParkingController.uploadQRScan(scanJson);
            UploadPowerParkingController.getExistingQrScan();
        Test.stopTest();
    }
}
@isTest
public with sharing class UploadFlashValetTestController {
    @isTest
    static void uploadCSVTest() {
        Site_Information__c SI = new Site_Information__c();
        SI.Name = 'Test Parking';
        SI.Tenant_Name__c = 'Bex Parking';
        SI.Type_of_Tenant_Data__c = 'Parking';
        SI.Stage__c = 'Active Contract';
        INSERT SI;

        Account account = new Account();
        account.Name = 'Test Parking Customer';
        account.Tenant_Name__c='Bex Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Contact con1 = new Contact();
        con1.lastname = 'Parker BEXFLashAccount';
        con1.email = 'con11@test.com';
        con1.accountId = account.Id;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Bex Parking';
        con1.Bex_Parking__c = true;
        INSERT con1;

        String invoiceJson = '{"0":{"location":"'+SI.Id+'","accountNumber":"2023764","contact":"Robert Hutchinson","event":"First Judicial District","status":"Paid","endDate":"28 Feb 2025","total":"$188.00","invoiceDate":"28 Feb 2025"},"1":{"location":"'+SI.Id+'","accountNumber":"2023764","contact":"Robert Hutchinson","event":"First Judicial District","status":"Paid","endDate":"28 Feb 2025","total":"$188.00","invoiceDate":"15 Apr 2025"}}';
        String accountJson = '{"0":{"accNumber":"2023763","contactName":"Accounts Payable","mobile":"","email":"apinvoices@atipt.com"},"1":{"accNumber":"2023764","contactName":"Robert Hutchinson","mobile":"(215) 683-7949","email":"robert.hutchinson@courts.phila.gov"}}';
        String locName = '{"0":"1676 International Drive","1":"2116 Market St. Lot","2":"3001 JFK Blvd","3":"405 Colorado Garage"}';
        UploadFlashValetController.getLocationList(locName);
        UploadFlashValetController.uploadInvoiceCSV(invoiceJson);
        UploadFlashValetController.uploadAccountCsv(accountJson);
    }
}
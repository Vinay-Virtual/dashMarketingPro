@isTest
public class SyncOlympiaParkItControllerTest {
    @testSetup
    static void setup() {
        Account account = new Account();
        account.Name = 'Olympia Parking Customer';
        account.Tenant_Name__c='Olympia Parking';
        account.Type_of_Tenant_Data__c='Parking';
        INSERT account; 

        Account account1  = [SELECT Id FROM Account WHERE Name = 'Olympia Parking Customer'];
        String accountId = account1.Id;
        Contact con1 = new Contact();
        con1.lastname = '11 Test 11';
        con1.email = 'con11@test.com';
        con1.ParkIt_Id__c = '11';
        con1.accountId = accountId;
        con1.Type_of_Tenant_Data__c = 'Parking';
        con1.Tenant_Name__c = 'Olympia Parking';
        INSERT con1;
        
        Contact con2 = new Contact();
        con2.lastname = '12 Test 12';
        con2.ParkIt_Id__c = '12';
        con2.email = 'con12@test.com';
        con2.accountId = accountId;
        con2.Type_of_Tenant_Data__c = 'Parking';
        con2.Tenant_Name__c = 'Olympia Parking';
        INSERT con2;

        Lead ld1 = new Lead();
        ld1.LastName = 'LTest 11';
        ld1.Email = 'lead11@test.com';
        ld1.Company = 'LTest 11';
        INSERT ld1;

        Lead ld2 = new Lead();
        ld2.LastName = 'LTest 12';
        ld2.Email = 'lead12@test.com';
        ld2.Company = 'LTest 12';
        INSERT ld2;
	
        Site_Information__c si = new Site_Information__c();
        si.Name = 'Test Parking';
        si.Alt_ParkIt_Name__c = 'Test Parking';
        si.Tenant_Name__c = 'Olympia Parking';
        si.Type_of_Tenant_Data__c = 'Parking';
        si.Stage__c = 'Active Contract';
        INSERT si;
        
        database.leadConvert lc = new database.leadConvert();
        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setLeadId(ld1.id);
        lc.setConvertedStatus(convertStatus.MasterLabel);
        lc.setDoNotCreateOpportunity(TRUE);
        lc.setAccountId(accountId);
        Database.LeadConvertResult lcr = Database.convertLead(lc);

        Parkit_Monthly_Subscription__c monthlySubs = new Parkit_Monthly_Subscription__c();
        monthlySubs.Parking_Location__c = si.Id;
        monthlySubs.Contact__c = con2.Id;
        monthlySubs.Start_Date__c = null;
        monthlySubs.End_Date__c = null;
        monthlySubs.Payment_Method__c = 'Card Auto';
        monthlySubs.Status__c = 'Active';
        monthlySubs.Tenant_Type__c = 'Parking';
        monthlySubs.Tenant_Name__c = 'Olympia Parking';
        INSERT monthlySubs;

        Map<String, Id> existingSubs = new Map<String, Id>();
        List<Parkit_Monthly_Subscription__c> getSubscriptions = [SELECT Id, Parking_Location__c, Contact__r.Name, Contact__r.ParkIt_Id__c, Start_Date__c, End_Date__c, Payment_Method__c FROM Parkit_Monthly_Subscription__c];
        if(getSubscriptions.size()>0){
            for(Parkit_Monthly_Subscription__c sub: getSubscriptions){
                existingSubs.put(sub.Contact__r.ParkIt_Id__c, sub.Id);
            }
        }

        // Parkit_Invoice__c invoice = new Parkit_Invoice__c();
        // invoice.Parkit_Monthly_Subscription__c = subsData.Id;
        // invoice.Parking_Location__c = subsParking;
        // invoice.Status__c = (String)getCSVData.get('status');
        // invoice.Invoice_Id__c = (String)getCSVData.get('invoiceId');
        // invoice.Contact__c = subsData.Contact__c;
        // invoice.Total_Paid__c = currencyFormat((String)getCSVData.get('paid'));
        // invoice.Balance__c = currencyFormat((String)getCSVData.get('balance'));
        // invoice.Total_Due__c = currencyFormat((String)getCSVData.get('totalDue'));
        // invoice.Tax__c = currencyFormat((String)getCSVData.get('tax'));
        // invoice.Processing__c = currencyFormat((String)getCSVData.get('processing'));
        // invoice.Net__c = currencyFormat((String)getCSVData.get('net'));
    }

    @isTest
    static void getSyncTest() {
        String activeJson = '{"0":{"address":"Test Parking","name":"11 Test 11","phone":"3105706462","email":"con11@test.com","startDate":"2023-05-06","endDate":"No End Date","method":"Card Auto"},"1":{"address":"Test Parking","name":"12 Test 12","phone":"3105706462","email":"con12@test.com","startDate":"2023-05-06","endDate":"No End Date","method":"Card Auto"},"2":{"address":"Test Parking","name":"LTest 11","phone":"3105706462","email":"lead11@test.com","startDate":"2023-05-07","endDate":"2020-05-08","method":"Card Auto"},"3":{"address":"Test Parking","name":"LTest 12","phone":"3105706462","email":"lead12@test.com","startDate":"2023-05-07","endDate":"2020-05-08","method":"Card Auto"},"4":{"address":"Test Parking","name":"112 New 12","phone":"3105706462","email":"new12@test.com","startDate":"2023-05-07","endDate":"No End Date","method":"Card Auto"}}';

        String pastJson = '{"0":{"address":"Test Parking","name":"11 Test 11","phone":"2488392221","startDate":"2023-05-15","endDate":"2023-05-19","status":"deny"},"1":{"address":"Test Parking","name":"12 Test 12","phone":"","startDate":"2020-06-03","endDate":"No End Date","status":"deny"},"2":{"address":"Test Parking","name":"LTest 11","phone":"","startDate":"2020-07-01","endDate":"No End Date","status":"deny"}}';

        String invoiceJson = '{"0":{"address":"Test Parking","status":"paid","invoiceId":"551384","name":"11 Test 11","paid":"$140.00","balance":"$0.00","totalDue":"$140.00","tax":"$0.00","processing":"$0.00","net":"$140.00","dateSent":"11/01/2023 11:38 PM","dateDue":"11/02/2023","datePaid":"11/01/2023"},"1":{"address":"Test Parking","status":"paid","invoiceId":"551715","name":"12 Test 12","paid":"$140.00","balance":"$0.00","totalDue":"$140.00","tax":"$0.00","processing":"$0.00","net":"$140.00","dateSent":"11/02/2023 10:31 PM","dateDue":"11/03/2023","datePaid":"11/02/2023"}}';
        Test.startTest();
            SyncOlympiaParkItController.uploadActiveAccountCSV(activeJson);
            SyncOlympiaParkItController.uploadPastAccountCSV(pastJson);
            SyncOlympiaParkItController.uploadInvoiceCSV(invoiceJson);
        Test.stopTest();
    }
}
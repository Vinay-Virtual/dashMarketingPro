@isTest
public with sharing class CreateParkingLocationControllerTest {
    @isTest
    static void locationFormTest(){
        Test.startTest();
            CreateParkingLocationController.getObjectRecordTypes('Site_Information__c','Power_Parking');
            CreateParkingLocationController.getObjectRecordTypes('Contact','Owner_Management_Group');
            String base64Data = 'iVBORw0KGgoAAAANSUhEUgAAAHoAAAB6CAYAAABwWUfkAAAACXBIWXMAABYlAAAWJQFJUiTwAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAABukSURBVHgB7V1fbFzVmf/OnbGd0CQY6oTQkDBJVlQBBI6KlEAhmUgLLVskElFp2b7grFb7tN3YD121q5UwUh+q7YOdbZ/6EucFdaWiOFKlbZeHjANdgVSUQYWwyy4wQKABp2CSQGzPzD37/c49Z3zm+tw7987csR06P2nsmXvv3Ln3fuf7zvf/EPXQQw899NBDDz300EMPPfTQQw899NDDnyMEXUcYLE4M5omG+aIL5NMwCXEj4T2pG1H/JdEcBS+gIqV81/Oo7PO2S6WxEv2ZYk0TGoTtJypKn4pCiMelJmaHKJGUr0qPptca4TcXJ4b5HgdxXXzvhXzE/TLR5mZLY2VKgTytMYC4OSauJ8UxZk9147gza';
            Id contentDocumentId = CreateParkingLocationController.uploadFiles('Test.png','png',base64Data);
            List<String> contentVersionIds = new List<String>();
            contentVersionIds.add(contentDocumentId);
            //ContentVersion contentVersionList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds];

            Site_Information__c SI = new Site_Information__c();
            SI.Name = 'Test 1';
            SI.Type_of_Tenant_Data__c = 'Parking';
            SI.Tenant_Name__c = 'Power Parking';
            SI.Stage__c = 'Active Contract';
            INSERT SI;
            CreateParkingLocationController.linkUploadedContent(SI.Id, contentVersionIds);
            CreateParkingLocationController.getLocation(SI.Id);
            CreateParkingLocationController.getAccountLists('Parking_Owner_Management_Group');
        Test.stopTest();
    }
}
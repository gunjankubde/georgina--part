@isTest
private class DTS_ContentVersionTriggerHandlerTest {

    @isTest
    static void testAfterInsert_ContentVersion_UpdatesChecklistItemStatus() {
        // Step 1: Create a DocumentChecklistItem
        BusinessLicenseApplication app = MP_TestDataCollector.createBusinessLicenseApplication('test','test','Submitted');
        DocumentChecklistItem dclItem = new DocumentChecklistItem(Name = 'Test DCL Item', ParentRecordId = app.Id, Status = 'Rejected');
        insert dclItem;

        // Step 2: Create a ContentVersion (which automatically creates a ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title = 'TestFile',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Dummy content')
        );
        insert cv;

        // Step 3: Get the generated ContentDocumentId
        ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        
        // Step 4: Link ContentDocument to the DocumentChecklistItem using ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedCV.ContentDocumentId,
            LinkedEntityId = dclItem.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        
        // Step 5: Insert another version of ContentVersion to trigger the afterInsert logic
        Test.startTest();

        ContentVersion cv2 = new ContentVersion(
            Title = 'TestFile V2',
            PathOnClient = 'TestFileV2.pdf',
            VersionData = Blob.valueOf('New content'),
            ContentDocumentId = insertedCV.ContentDocumentId
        );
        insert cv2;

        Test.stopTest();

        // Step 6: Verify that DocumentChecklistItem's status is updated to 'New'
        DocumentChecklistItem updatedDcl = [SELECT Id, Status FROM DocumentChecklistItem WHERE Id = :dclItem.Id];
        System.assertEquals('New', updatedDcl.Status, 'Status should be updated to New');
    }
}
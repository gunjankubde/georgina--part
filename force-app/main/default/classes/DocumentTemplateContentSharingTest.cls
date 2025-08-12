@isTest
private class DocumentTemplateContentSharingTest {

    @testSetup
    static void setupData() {
        // Create a dummy ContentDocument
        ContentVersion cv = new ContentVersion(
            Title = 'Test Doc',
            PathOnClient = 'TestDoc.pdf',
            VersionData = Blob.valueOf('Test Content')
        );
        insert cv;

        // Query the ContentDocumentId from inserted ContentVersion
        ContentVersion insertedVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        // Create a ContentDocumentLink with the fixed LinkedEntityId
        insert new ContentDocumentLink(
            ContentDocumentId = insertedVersion.ContentDocumentId,
            LinkedEntityId = '0DBau0000006bL3',
            ShareType = 'V'
        );
    }

    @isTest
    static void testInsertWithNewContentDocumentId() {
        // Create a new ContentVersion to get a unique ContentDocumentId
        ContentVersion cvNew = new ContentVersion(
            Title = 'New Doc',
            PathOnClient = 'NewDoc.pdf',
            VersionData = Blob.valueOf('New Content')
        );
        insert cvNew;
		
        DocumentTemplate temp = new DocumentTemplate();
        temp.name = 'test';
        temp.Type = 'MicrosoftWord';
        temp.TokenMappingType = 'JSON';
        temp.TokenMappingMethodType = 'OmniDataTransform';
        insert temp; 
        ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cvNew.Id];
		
        // Insert DocumentTemplateContentDoc with new ContentDocumentId
        DocumentTemplateContentDoc doc = new DocumentTemplateContentDoc(
            ContentDocumentId = insertedCV.ContentDocumentId,
            name = 'Test',
            DocumentTemplateId = temp.Id
        );
        insert doc;

        // Verify ContentDocumentLink was created
        List<ContentDocumentLink> links = [
            SELECT Id FROM ContentDocumentLink 
            WHERE ContentDocumentId = :insertedCV.ContentDocumentId AND LinkedEntityId = '0DBau0000006bL3'
        ];
        System.assertEquals(1, links.size(), 'Should create ContentDocumentLink');
    }

   @isTest
    static void testInsertWithExistingContentDocumentId() {
        // Get existing ContentDocumentId from test setup
        ContentDocumentLink existingLink = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = '0DBau0000006bL3' LIMIT 1];
		
        DocumentTemplate temp = new DocumentTemplate();
        temp.name = 'test';
        temp.Type = 'MicrosoftWord';
        temp.TokenMappingType = 'JSON';
        temp.TokenMappingMethodType = 'OmniDataTransform';
        insert temp; 
        
        // Insert a DocumentTemplateContentDoc with the same ContentDocumentId
        DocumentTemplateContentDoc doc = new DocumentTemplateContentDoc(
            ContentDocumentId = existingLink.ContentDocumentId,
			name = 'Test',
            DocumentTemplateId = temp.Id
        );
        insert doc;

        // Should not create duplicate link
        List<ContentDocumentLink> links = [
            SELECT Id FROM ContentDocumentLink 
            WHERE ContentDocumentId = :existingLink.ContentDocumentId AND LinkedEntityId = '0DBau0000006bL3'
        ];
        System.assertEquals(1, links.size(), 'Should NOT create duplicate ContentDocumentLink');
    }
}
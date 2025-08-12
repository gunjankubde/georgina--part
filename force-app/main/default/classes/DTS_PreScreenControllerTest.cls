@isTest
public class DTS_PreScreenControllerTest {

    @testSetup
    static void setupData() {
        
        BusinessLicenseApplication application = MP_TestDataCollector.createBusinessLicenseApplication('Test','Permit','Submitted');
        
        BusinessLicenseApplication application2 = MP_TestDataCollector.createBusinessLicenseApplication('Testing','Permit','Submitted');
        

        // Create DTS_Application_Checklist_Item__c record
        DTS_Application_Checklist_Item__c checklistItem = new DTS_Application_Checklist_Item__c(
            Parent_Application__c = application.Id,
            Regulatory_Authorization_Type__c = [select id from RegulatoryAuthorizationType where Name = 'Testing'][0].id,
            Related_Application__c = application2.Id
        );
        insert checklistItem;

        // Create a DocumentChecklistItem
        DocumentChecklistItem dci = new DocumentChecklistItem(
            Name = 'Business License Document',
            ParentRecordId = application.Id,
            Status = 'Submitted'
        );
        insert dci;

        // Create ContentDocument and ContentDocumentLink
        ContentVersion cv = new ContentVersion(
            Title = 'LicenseFile',
            PathOnClient = 'License.pdf',
            VersionData = Blob.valueOf('Test data')
        );
        insert cv;

        ContentDocument cd = [SELECT Id FROM ContentDocument LIMIT 1];

        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cd.Id,
            LinkedEntityId = dci.Id,
            ShareType = 'V'
        );
        insert cdl;
    }

    @isTest
    static void testGetChildApplicationList() {
        BusinessLicenseApplication bla = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];
        Test.startTest();
        List<DTS_PreScreenController.ChildApplication> results = DTS_PreScreenController.getChildApplicationList(bla.Id);
        Test.stopTest();
        System.assertEquals(1, results.size());
        System.assertEquals('Testing', results[0].applicationType);
    }

    @isTest
    static void testGetDocumentChecklist() {
        BusinessLicenseApplication bla = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];
        Test.startTest();
        List<DTS_PreScreenController.DocumentChecklist> results = DTS_PreScreenController.getDocumentCheckList(bla.Id);
        Test.stopTest();
        System.assertEquals(1, results.size());
        System.assertEquals('Business License Document', results[0].documentName);
    }

    @isTest
    static void testSearchApplications() {
        Test.startTest();
        BusinessLicenseApplication bla = [select DTS_FileNumber__c from BusinessLicenseApplication where LicenseType.Name = 'testing'];
        bla.DTS_FileNumber__c = 'Test-001';
        update bla;
        
        List<BusinessLicenseApplication> apps = DTS_PreScreenController.searchApplications('Test-001', 'testing');

        Test.stopTest();
        System.assert(!apps.isEmpty(), 'Expected to find matching applications');
    }

    @isTest
    static void testLinkApplication() {
        DTS_Application_Checklist_Item__c item = [SELECT Id FROM DTS_Application_Checklist_Item__c LIMIT 1];
        BusinessLicenseApplication app = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];

        Test.startTest();
        DTS_PreScreenController.linkApplication(item.Id, app.Id);
        Test.stopTest();

        DTS_Application_Checklist_Item__c updated = [SELECT Related_Application__c FROM DTS_Application_Checklist_Item__c WHERE Id = :item.Id];
        System.assertEquals(app.Id, updated.Related_Application__c);
    }
}
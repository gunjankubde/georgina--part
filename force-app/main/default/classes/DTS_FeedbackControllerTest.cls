/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : 07-21-2025
 * @last modified by   : MuniPaaS Corporation (AKM)
 * Ver       Date                Author                    Modification
 * 1.0       Thu Jul 17 2025           Deep Desai                   Initial Version
 ***/
@isTest
public class DTS_FeedbackControllerTest {

    @TestSetup
    static void makeData(){
        // Step 1: Create a RegulatoryAuthorizationType with a valid file number format
        RegulatoryAuthorizationType rat = new RegulatoryAuthorizationType(
            Name = 'Sample Type',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}',
            Feedback_Type__c =  'General;Peer Review'
        );
        insert rat;


        // Step 2: Create a BusinessLicenseApplication with a reference to the RAT
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            Category = 'Permit',
            AppliedDate = System.now(),
            LicenseTypeId = rat.Id,
            Status = 'Draft'
        );
        insert app;
        
    }


    @IsTest
    static void testGetDependentApplications() {

        // Call the method to get dependent applications
        List<RegulatoryAuthorizationType> result = DTS_FeedbackController.getDependentApplications();

        // Assert that the result is not null and contains at least one record
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Result should contain at least one record');

        // Assert that the test record is present in the result
        Boolean testRecordFound = false;
        for (RegulatoryAuthorizationType regAuthType : result) {
            if (regAuthType.Name == 'Sample Type') {
                testRecordFound = true;
                break;
            }
        }
        System.assert(testRecordFound, 'Test record should be present in the result');
    }

    @IsTest
    static void testGetChecklistItems() {

        Id applicationId = [SELECT Id FROM BusinessLicenseApplication LIMIT 1].Id;
        string feedbackType = DTS_FeedbackController.getFeedbackTypePicklistValues() [0];
        // Create a test DTS Application Feedback record
        DTS_Application_Feedback__c testFeedback = new DTS_Application_Feedback__c(Feedback_Type__c = feedbackType, Application__c= applicationId);
        insert testFeedback;

        // Create a test Document Checklist Item record associated with the feedback
        DocumentChecklistItem testChecklistItem = new DocumentChecklistItem(
            Name = 'Test Checklist Item',
            DTS_Application_Feedback__c = testFeedback.Id,
            Status = 'New',
            ParentRecordId = applicationId
        );
        insert testChecklistItem;

        // Call the method to get checklist items
        List<DocumentChecklistItem> result = DTS_FeedbackController.getChecklistItems(testFeedback.Id);

        // Assert that the result is not null and contains at least one record
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Result should contain at least one record');

        // Assert that the test record is present in the result
        Boolean testRecordFound = false;
        for (DocumentChecklistItem checklistItem : result) {
            if (checklistItem.Name == 'Test Checklist Item') {
                testRecordFound = true;
                break;
            }
        }
        System.assert(testRecordFound, 'Test record should be present in the result');
    }

@IsTest
    static void testSaveFeedbackForm() {
      
    }



    @isTest
    static void testGetValues() {

        Test.startTest();
        List<RegulatoryAuthorizationType> getApplicationTypes = DTS_FeedbackController.getApplicationTypes();
        List<DocumentType> getDocumentTypes = DTS_FeedbackController.getDocumentTypes('s', new List<Id>());
        List<DTS_Application_Checklist_Item__c> loadApplicationChecklistItems = DTS_FeedbackController.loadApplicationChecklistItems(null);
        List<DocumentChecklistItem> loadDocumentChecklistItems = DTS_FeedbackController.loadDocumentChecklistItems(null);
        Map<String,String> getApplicationRequirementPicklistValues = DTS_FeedbackController.getApplicationRequirementPicklistValues();
        Map<String,String> getDocumentRequirementPicklistValues = DTS_FeedbackController.getDocumentRequirementPicklistValues();
        Map<String,String> getDocumentStatusPicklistValues = DTS_FeedbackController.getDocumentStatusPicklistValues();
        List<String> getFeedbackTypePicklistValues = DTS_FeedbackController.getFeedbackTypePicklistValues();
        List<MP_LookupSearchResult> loadExistingDocumentChecklistItems = DTS_FeedbackController.loadExistingDocumentChecklistItems(null);
        DTS_FeedbackFormApexObject loadFeedbackForm = DTS_FeedbackController.loadFeedbackForm(null);
        List<DocumentChecklistItem> getChecklistItems = DTS_FeedbackController.getChecklistItems(null);
        List<RegulatoryAuthorizationType> getDependentApplications = DTS_FeedbackController.getDependentApplications();
        Test.stopTest();
    }

    @isTest
    static void testUpsertItemsFlow() {
        // Setup
        RegulatoryAuthorizationType rat = [SELECT Id, Name FROM RegulatoryAuthorizationType LIMIT 1];
        BusinessLicenseApplication app = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];

        DTS_Application_Feedback__c feedback = new DTS_Application_Feedback__c(
            Feedback_Type__c = 'General',
            Application__c = app.Id
        );
        insert feedback;

        DocumentChecklistItem dci = new DocumentChecklistItem(
            Name = 'Document A',
            Requirement_Level__c = 'Required',
            Status = 'New',
            ParentRecordId = app.Id
        );

        DTS_Application_Checklist_Item__c aci = new DTS_Application_Checklist_Item__c(
            Regulatory_Authorization_Type__c = rat.Id,
            Requirement_Level__c = 'Required',
            Parent_Application__c = app.Id
        );

        DTS_Feedback_Item__c dfi = new DTS_Feedback_Item__c(
            Comments__c = 'Doc feedback',
            DocumentName__c = 'Document A'
        );

        DTS_Feedback_Item__c afi = new DTS_Feedback_Item__c(
            Comments__c = 'App feedback',
            DocumentName__c = rat.Name
        );

        DTS_FeedbackController.ChecklistInput input = new DTS_FeedbackController.ChecklistInput();
        input.feedbackId = feedback.Id;
        input.documentChecklistItems = new List<DocumentChecklistItem>{ dci };
        input.applicationchecklistItems = new List<DTS_Application_Checklist_Item__c>{ aci };
        input.documentFeedbackItems = new List<DTS_Feedback_Item__c>{ dfi };
        input.applicationFeedbackItems = new List<DTS_Feedback_Item__c>{ afi };

        Test.startTest();
        DTS_FeedbackController.upsertItemsFlow(new List<DTS_FeedbackController.ChecklistInput>{ input });
        Test.stopTest();

    }

}
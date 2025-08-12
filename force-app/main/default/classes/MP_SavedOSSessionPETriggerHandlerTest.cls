@isTest
public with sharing class MP_SavedOSSessionPETriggerHandlerTest {
    @isTest
    public static void testResumeUrl() {
        BusinessLicenseApplication bla = MP_TestDataCollector.createBusinessLicenseApplication('Test','Permit','Draft');
        
        OmniScriptSavedSession session = new OmniScriptSavedSession(
            Name = 'Test Session',
            resumeUrl = 'https://example.com/',
            RelatedRecordIdentifier = bla.Id
        );
        insert session;

        // Step 3: Simulate the platform event (MP_Saved_OS_Session_PE__e)
        Test.startTest();

        
        MP_SavedOSSessionPETriggerHandler handler = new MP_SavedOSSessionPETriggerHandler();

        
        MP_Saved_OS_Session_PE__e mockEvent = new MP_Saved_OS_Session_PE__e(
            OmniScriptSavedSessionId__c = session.Id
        );

        Database.SaveResult sr = EventBus.publish(mockEvent);

        Test.stopTest();

        
        BusinessLicenseApplication updatedBla = [
            SELECT Id, MP_Resume_Application_Link__c FROM BusinessLicenseApplication WHERE Id = :bla.Id
        ];

        System.assertEquals('https://example.com/', updatedBla.MP_Resume_Application_Link__c);
    }
    
    @isTest
    public static void testResumeUrlAfterUpdate() {
        BusinessLicenseApplication bla = MP_TestDataCollector.createBusinessLicenseApplication('Test','Permit','Draft');
        
        OmniScriptSavedSession session = new OmniScriptSavedSession(
            Name = 'Test Session',
            resumeUrl = 'https://example.com/',
            RelatedRecordIdentifier = bla.Id
        );
        insert session;
        
        session.name = 'Test';
        update session;

        // Step 3: Simulate the platform event (MP_Saved_OS_Session_PE__e)
        Test.startTest();

        
        MP_SavedOSSessionPETriggerHandler handler = new MP_SavedOSSessionPETriggerHandler();

        
        MP_Saved_OS_Session_PE__e mockEvent = new MP_Saved_OS_Session_PE__e(
            OmniScriptSavedSessionId__c = session.Id
        );

        Database.SaveResult sr = EventBus.publish(mockEvent);

        Test.stopTest();

        
        BusinessLicenseApplication updatedBla = [
            SELECT Id, MP_Resume_Application_Link__c FROM BusinessLicenseApplication WHERE Id = :bla.Id
        ];

        System.assertEquals('https://example.com/', updatedBla.MP_Resume_Application_Link__c);
    }
}
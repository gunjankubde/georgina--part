/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Tue Jun 03 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Tue Jun 03 2025           Deep Desai                   Initial Version
 ***/

@isTest
private class DTS_ApplicationMilestoneControllerTest {

    @isTest
    static void testGetAllMilestones_withData() {
        // Step 1: Create a RegulatoryAuthorizationType with a valid file number format
        RegulatoryAuthorizationType authType = new RegulatoryAuthorizationType(
            Name = 'Sample Type',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}'
        );
        insert authType;

        // Step 2: Create a BusinessLicenseApplication with a reference to the RAT
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            Category = 'Permit',
            AppliedDate = System.now(),
            LicenseTypeId = authType.Id
        );
        insert app;

        // Create an Application Timeframe
        DTS_Application_Timeframe_Definition__c timeframe = new DTS_Application_Timeframe_Definition__c(
            Regulatory_Authorization_Type__c = authType.Id,
            From_Application_Stage__c = 'Submitted,In Review',
            To_Application_Stage__c = 'Application Deemed Complete',
            No_of_Days__c = 30
        );
        insert timeframe;

        // Create Open Milestone
        DTS_Application_Milestone__c openMilestone = new DTS_Application_Milestone__c(
            Application__c = app.Id,
            Milestone_Start_Stage__c = 'Initial Review',
            Stage_Due_Date__c = Date.today().addDays(10),
            Application_Timeframe__c = timeframe.Id
        );
        insert openMilestone;

        // Create Closed Milestone
        DTS_Application_Milestone__c closedMilestone = new DTS_Application_Milestone__c(
            Application__c = app.Id,
            Milestone_Start_Stage__c = 'Pre-Screen',
            Stage_Due_Date__c = Date.today().addDays(-5),
            Actual_Completion_Date__c = Date.today().addDays(-1),
            Application_Timeframe__c = timeframe.Id
        );
        insert closedMilestone;

        Test.startTest();
        List<DTS_ApplicationMilestoneController.milestoneWrapper> results =
            DTS_ApplicationMilestoneController.getAllMilestones(app.Id);
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should return both open and closed milestones');

        for (DTS_ApplicationMilestoneController.milestoneWrapper mw : results) {
            System.assertNotEquals(null, mw.id, 'Milestone ID should be present');
            System.assertNotEquals(null, mw.fromStage, 'From Stage should be set');
            System.assertNotEquals(null, mw.toStage, 'To Stage should be set');
            System.assertNotEquals(null, mw.status, 'Status should be computed');
        }
    }

    @isTest
    static void testGetAllMilestones_emptyInput() {
        Test.startTest();
        List<DTS_ApplicationMilestoneController.milestoneWrapper> results =
            DTS_ApplicationMilestoneController.getAllMilestones(null);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for null applicationId');
    }
}
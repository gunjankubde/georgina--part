/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Thu Jul 17 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Thu Jul 17 2025           Deep Desai                   Initial Version
 ***/

@isTest
private class DTS_MilestoneCalculatorTest {

    @isTest
    static void testMilestoneCreationAndCompletion() {
        // Create Regulatory Authorization Type
        RegulatoryAuthorizationType regType = new RegulatoryAuthorizationType(
            Name = 'Site Plan Control',
            DTS_File_Number_Format__c = 'SPC-{YYYY}-{0000}'
        );
        insert regType;

        // Create Timeframe Definition
        DTS_Application_Timeframe_Definition__c timeframe = new DTS_Application_Timeframe_Definition__c(
            Regulatory_Authorization_Type__c = regType.Id,
            From_Application_Stage__c = 'Submitted,In Review',
            To_Application_Stage__c = 'Application Deemed Complete',
            No_of_Days__c = 30
        );
        insert timeframe;

        // Create Application in FROM stage
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            LicenseTypeId = regType.Id,
            Status = 'Submitted',
            Category = 'Permit',
            AppliedDate = System.now()
        );
        insert app;

        // Run milestone evaluation
        DTS_MilestoneCalculator.evaluateMilestones(new List<BusinessLicenseApplication>{ app });

        // Assert milestone was created
        DTS_Application_Milestone__c milestone = [
            SELECT Id, Application__c, Application_Timeframe__c, Milestone_Start_Stage__c,
                   Stage_Due_Date__c, Actual_Completion_Date__c, Milestone_End_Stage__c
            FROM DTS_Application_Milestone__c
            WHERE Application__c = :app.Id
            LIMIT 1
        ];

        System.assertEquals(app.Id, milestone.Application__c);
        System.assertEquals('Submitted', milestone.Milestone_Start_Stage__c);
        System.assertEquals(null, milestone.Actual_Completion_Date__c);

        // Simulate reaching TO stage
        app.Status = 'Application Deemed Complete';
        update app;

        // Re-run milestone evaluator for status change
        DTS_MilestoneCalculator.evaluateMilestones(new List<BusinessLicenseApplication>{ app });

        // Refresh milestone
        milestone = [
            SELECT Actual_Completion_Date__c, Milestone_End_Stage__c
            FROM DTS_Application_Milestone__c
            WHERE Id = :milestone.Id
        ];

        System.assertNotEquals(null, milestone.Actual_Completion_Date__c, 'Milestone should be marked complete');
        System.assertEquals('Application Deemed Complete', milestone.Milestone_End_Stage__c);
    }
}
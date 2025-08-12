/**
 * @description       : 
 * @author            : Chitty Priya (pc@munipaas.com)
 * @group             : 
 * @last modified on  : 28-05-2025
 * @last modified by  : Chitty Priya (pc@munipaas.com)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   28-05-2025   Chitty Priya (pc@munipaas.com)   Initial Version
**/

@isTest
private class DTS_ApplicationTriggerHandlerTest {

    @isTest
    static void testAutoGenerateApplicationNumber() {
        // Step 1: Create a RegulatoryAuthorizationType with a valid file number format
        RegulatoryAuthorizationType rat = new RegulatoryAuthorizationType(
            Name = 'Sample Type',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}'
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
        
        //  BusinessLicenseApplication app1 = new BusinessLicenseApplication(
        //     Category = 'Permit',
        //     AppliedDate = System.now().addDays(5),
        //     LicenseTypeId = rat.Id,
        //     Status = 'Draft'
        // );
        // insert app1;

        app.Status = 'Submitted';
        //app1.Status = 'Submitted';
        Update app;
       // Update app1;


        // Step 3: Retrieve the inserted application to verify DTS_FileNumber__c was set
        List<BusinessLicenseApplication> insertedApp = [
            SELECT DTS_FileNumber__c FROM BusinessLicenseApplication ORDER BY AppliedDate LIMIT 2
        ];

        // Step 4: Construct the expected file number
        String currentYear = String.valueOf(Date.today().year());
        String expectedPrefix = 'LIC-' + currentYear + '-0001';
        String expectedPrefix1 = 'LIC-' + currentYear + '-0002';

        // Step 5: Assert
        //System.assertEquals(expectedPrefix1, insertedApp[0].DTS_FileNumber__c, 'File number format does not match expected pattern');
        //System.assertEquals(expectedPrefix1, insertedApp[1].DTS_FileNumber__c, 'File number format does not match expected pattern');
    }

    @isTest
    static void testNoFormatDefined() {
        // Insert RAT without format
        RegulatoryAuthorizationType rat = new RegulatoryAuthorizationType(
            Name = 'No Format Type'
            // DTS_File_Number_Format__c is null
        );
        insert rat;

        // Insert BusinessLicenseApplication (should not crash)
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            Category = 'Permit',
            AppliedDate = System.now(),
            LicenseTypeId = rat.Id
        );
        insert app;

        BusinessLicenseApplication result = [
            SELECT DTS_FileNumber__c FROM BusinessLicenseApplication WHERE Id = :app.Id
        ];

        // Should not have a file number since format is missing
        System.assertEquals(null, result.DTS_FileNumber__c, 'File number should be null if format is not defined');
    }
}
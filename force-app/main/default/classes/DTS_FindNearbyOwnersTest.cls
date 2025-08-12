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
private class DTS_FindNearbyOwnersTest {

    @TestSetup
    static void makeData(){
     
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
            LicenseTypeId = authType.Id,
            DTS_FileNumber__c = 'LIC-2019-0924'
        );
        insert app;
    }


@IsTest
    static void testFindOwners() {
        BusinessLicenseApplication app = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];
        DTS_FindNearbyOwners.FlowInput fi = new DTS_FindNearbyOwners.FlowInput();
        fi.applicationId = app.Id;
        fi.distance = '100';
        List<DTS_FindNearbyOwners.FlowInput> fis = new List<DTS_FindNearbyOwners.FlowInput>{fi};
        Test.startTest();
        DTS_FindNearbyOwners.findOwners(fis);
        Test.stopTest();
    }
}
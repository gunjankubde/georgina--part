/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   06-02-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
@isTest
public class DTS_ApplicationDetailControllerTest {
    @isTest
    static void testGetGroupedAnswers() {
        // Setup test data
        Account acct = new Account(Name = 'Test Account');
        insert acct;

        // Create required RegulatoryAuthorizationType record
        RegulatoryAuthorizationType licenseType = new RegulatoryAuthorizationType(Name = 'Standard License');
        insert licenseType;

        // Create BusinessLicenseApplication record
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            AppliedDate = Date.today(),
            LicenseTypeId = licenseType.Id,
            Category = 'TestCategory'
        );
        insert app;

        // Insert grouped answers
        List<DTS_ApplicationDetail__c> details = new List<DTS_ApplicationDetail__c>{
            new DTS_ApplicationDetail__c(
                Application__c = app.Id,
                Section__c = 'Section A',
                Section_Order__c = 1,
                Order__c = 1,
                Question_Asked__c = 'Q1',
                Data_Type__c = 'Text',
                Answer_Text__c = 'Answer 1'
            ),
            new DTS_ApplicationDetail__c(
                Application__c = app.Id,
                Section__c = 'Section A',
                Section_Order__c = 1,
                Order__c = 2,
                Question_Asked__c = 'Q2',
                Data_Type__c = 'Text',
                Answer_Text__c = 'Answer 2'
            ),
            new DTS_ApplicationDetail__c(
                Application__c = app.Id,
                Section__c = 'Section B',
                Section_Order__c = 2,
                Order__c = 1,
                Question_Asked__c = 'Q3',
                Data_Type__c = 'Checkbox',
                Answer_Boolean__c = true
            )
        };
        insert details;

        Test.startTest();
        Map<String, List<DTS_ApplicationDetail__c>> result = DTS_ApplicationDetailController.getGroupedAnswers(app.Id);
        Test.stopTest();

        System.assertEquals(2, result.size(), 'There should be 2 sections returned');
        System.assertEquals(2, result.get('Section A').size(), 'Section A should have 2 entries');
        System.assertEquals(1, result.get('Section B').size(), 'Section B should have 1 entry');
    }
}
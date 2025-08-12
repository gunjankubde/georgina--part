@isTest
private class DTS_CreateChildApplicationsTest {

    @testSetup
    static void setup() {
        // Create Regulatory Authorization Types
        RegulatoryAuthorizationType reg2 = new RegulatoryAuthorizationType(Name = 'Demolition');
        insert reg2;

        // Create a Business License Application
        Contact contact = new Contact(LastName = 'Singh');
        insert contact;
		
        BusinessLicenseApplication application = MP_TestDataCollector.createBusinessLicenseApplication('Pool Enclosure','Permit','Submitted');
		RegulatoryAuthorizationType reg1 = [select id from RegulatoryAuthorizationType where name = 'Pool Enclosure'];
        
        // Create related dependencies
        DTS_RegAuthTypeDependency__c dep1 = new DTS_RegAuthTypeDependency__c(
            DependentRegAuthType__c = reg2.Id,
            ParentRegulatoryAuthType__c = reg1.Id
        );
        insert dep1;

        DTS_RegAuthTypeDependency__c dep2 = new DTS_RegAuthTypeDependency__c(
            ParentRegulatoryAuthType__c = reg1.Id,
            Dependent_Document__c = 'TestDocument'
        );
        insert dep2;
    }

    @isTest
    static void testCallMethodSuccess() {
        BusinessLicenseApplication app = [SELECT Id FROM BusinessLicenseApplication LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'CreateApplication' => new Map<String, Object>{'ApplicationId' => app.Id},
            'isPool' => true,
            'isDemolish' => true
        };

        Map<String, Object> args = new Map<String, Object>{
            'input' => inputMap,
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };

        DTS_CreateChildApplications callable = new DTS_CreateChildApplications();

        Test.startTest();
        Object result = callable.call('createChildApplications', args);
        Test.stopTest();

        System.assertEquals(true, result, 'Expected the result to be true');

        // Assert checklist items and document checklist created
        List<DTS_Application_Checklist_Item__c> items = [
            SELECT Id, Regulatory_Authorization_Type__c FROM DTS_Application_Checklist_Item__c
        ];
        System.assert(items.size() > 0, 'Checklist items should be created');

        List<DocumentChecklistItem> docs = [
            SELECT Id, Name FROM DocumentChecklistItem
        ];
        System.assert(docs.size() > 0, 'Document checklist items should be created');
    }

    @isTest
    static void testInvokeMethodWithUnknownAction() {
        DTS_CreateChildApplications callable = new DTS_CreateChildApplications();

        Map<String, Object> args = new Map<String, Object>{
            'input' => new Map<String, Object>(),
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };

        Test.startTest();
        Object result = callable.call('invalidMethod', args);
        Test.stopTest();

        System.assertEquals(true, result, 'Expected fallback to true even with unknown action');
    }

    @isTest
    static void testCreateNewChildApplication() {
        BusinessLicenseApplication app = [SELECT Id, PrimaryOwnerId FROM BusinessLicenseApplication LIMIT 1];
        RegulatoryAuthorizationType reg = [SELECT Id FROM RegulatoryAuthorizationType LIMIT 1];

        DTS_CreateChildApplications callable = new DTS_CreateChildApplications();

        Test.startTest();
        BusinessLicenseApplication child = callable.createNewChildApplication(app, reg.Id);
        Test.stopTest();

        System.assertEquals(app.PrimaryOwnerId, child.PrimaryOwnerId);
        System.assertEquals('New', child.Status);
        System.assertEquals('Permit', child.Category);
        System.assertEquals(reg.Id, child.LicenseTypeId);
    }
}
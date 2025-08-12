@isTest
private class DTS_CoApplicantsTest {

    @testSetup
    static void setupData() {
        
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Plus Login User' LIMIT 1].id;
        User adminuser = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'adminuser' + DateTime.now().getTime() + '@example.com',
            Lastname = 'Test',
            UserRoleId = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Administrator' Limit 1].Id
        );
        insert adminuser;

		System.runAs(adminUser){
            Account acc = new Account(Name = 'Test Account', OwnerId = adminUser.Id);
    		insert acc;
            Contact contact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = acc.Id);
        	insert contact;
            User user = new User(
                Alias = 'tuser',
                Email = 'testuser@example.com',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = profileId,
                TimeZoneSidKey = 'America/Los_Angeles',
                UserName = 'testuser' + DateTime.now().getTime() + '@example.com',
                ContactId = contact.Id,
                Lastname = 'Testing'
            );
            insert user;
            //MP_TestDataCollector.createRegulatoryAuthorizationType('Project','Permit');
            //MP_TestDataCollector.createRegulatoryAuthorizationType('Project2','Permit');
            BusinessLicenseApplication bla = MP_TestDataCollector.createBusinessLicenseApplication('Project','Permit','Draft');
            BusinessLicenseApplication bla2 = MP_TestDataCollector.createBusinessLicenseApplication('Project2','Permit','Draft');
            MP_TestDataCollector.createRegAuthTypeDependency('Project','Project2','Agent');
        }
    }

    @isTest
    static void testCallWithCreateUsers() {
        // Mock input CoApplicant data
        Map<String, Object> coApplicantEntry = new Map<String, Object>{
            'CoApplicantEmail' => 'coapplicant@example.com',
            'CoApplicantFirstName' => 'Jane',
            'CoApplicantLastName' => 'Doe',
            'CoApplicantPhone' => '1234567890',
            'CoApplicantTypeBlock' => new List<String>{'Agent'}
        };

        Map<String, Object> coApplicantData = new Map<String, Object>{
            'CoApplicants' => new List<Map<String, Object>>{coApplicantEntry},
            'ApplicationId' => [SELECT Id FROM BusinessLicenseApplication LIMIT 1].Id
        };

        Map<String, Object> args = new Map<String, Object>{
            'input' => new Map<String, Object>{ 'CoApplicantData' => coApplicantData },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };

        Test.startTest();
        System.runAs([select id from user where lastname = 'testing'][0]){
            DTS_CoApplicants service = new DTS_CoApplicants();
        	Object result = service.call('createUsers', args);	
        }
        
        Test.stopTest();

        // Validate output or inserted participants
        List<PublicApplicationParticipant> insertedParticipants = [
            SELECT Id, Role FROM PublicApplicationParticipant WHERE Role = 'Agent'
        ];
        System.assertEquals(1, insertedParticipants.size(), 'One participant should be created');
    }

    @isTest
    static void testInvokeMethodInvalidAction() {
        Map<String, Object> args = new Map<String, Object>{
            'input' => new Map<String, Object>(),
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };

        DTS_CoApplicants service = new DTS_CoApplicants();
        Object result = service.call('invalidAction', args);
        System.assertEquals(true, result, 'Invalid action should return true but not perform work');
    }
    
    @isTest
    static void testCreateAssignedDependentApplication() {
        
        list<BusinessLicenseApplication> app = [Select id from BusinessLicenseApplication];
        Contact c = new Contact();
        c.lastname = 'test';
        c.email = 't@t.c';
        insert c;
        PublicApplicationParticipant participation = new PublicApplicationParticipant();
        participation.ParticipantId = c.id;
        participation.ApplicationId = app[0].id;
        participation.Role = 'Agent';
        insert participation;
        
        Map<String, Object> args2 = new Map<String, Object>{
            'input' => new Map<String, Object>{ 'ApplicationId' => app[0].id },
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };

        Test.startTest();
        
            DTS_CoApplicants service = new DTS_CoApplicants();
        	Object result = service.call('createAssignedDependentApplication', args2);	
        
        Test.stopTest();

        // Validate output or inserted participants
        List<DTS_Application_Checklist_Item__c> checklistItem = [
            SELECT Id FROM DTS_Application_Checklist_Item__c
        ];
        System.assertEquals(1, checklistItem.size(), 'One participant should be created');
    }

}
@isTest
public class DTS_BusinessApplicationShareBatchTest {

    @isTest
    static void testBatchWithApplicationIds() {
       // Create dummy Contact and User
        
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
            // Create dummy BusinessLicenseApplication
            BusinessLicenseApplication bla = MP_TestDataCollector.createBusinessLicenseApplication('Project','Permit','Draft');
            BusinessLicenseApplication bla2 = MP_TestDataCollector.createBusinessLicenseApplication('Test','Permit','Draft');
            insert new DTS_Application_Checklist_Item__c(Parent_Application__c = bla.Id,Related_Application__c =bla2.Id, DTS_Is_ParentApplication__c =true );
            // Create dummy PublicApplicationParticipant
            PublicApplicationParticipant participant = new PublicApplicationParticipant(
                ApplicationId = bla2.Id,
                ParticipantId = contact.Id
            );
            insert participant;
            Test.startTest();
            DTS_BusinessApplicationShareBatch batch = new DTS_BusinessApplicationShareBatch(new List<Id>{ bla.Id }, 'ApplicationIds');
            Database.executeBatch(batch, 1);
            Test.stopTest();
    
            List<BusinessLicenseApplicationShare> shares = [
                SELECT Id, ParentId, UserOrGroup.Name, AccessLevel, RowCause
                FROM BusinessLicenseApplicationShare
                WHERE ParentId = :bla.Id
            ];
            System.assertEquals(2, shares.size(), 'A share record should have been created.');
        }
        
    }
/*
    @isTest
    static void testBatchWithParticipantIds() {
        // Create dummy Contact and User
        Contact contact = new Contact(FirstName = 'Test', LastName = 'User');
        insert contact;

        User user = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Customer Community Plus Login User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser' + DateTime.now().getTime() + '@example.com',
            ContactId = contact.Id,
            Lastname = 'Test'
        );
        insert user;

        // Create dummy BusinessLicenseApplication
        BusinessLicenseApplication bla = MP_TestDataCollector.createBusinessLicenseApplication('Test','Permit','Draft');
        // Create dummy PublicApplicationParticipant
        PublicApplicationParticipant participant = new PublicApplicationParticipant(
            ApplicationId = bla.Id,
            ParticipantId = contact.Id
        );
        insert participant;

        Test.startTest();
        DTS_BusinessApplicationShareBatch batch = new DTS_BusinessApplicationShareBatch(new List<Id>{ contact.Id }, 'ParticipantIds');
        Database.executeBatch(batch, 1);
        Test.stopTest();

        List<BusinessLicenseApplicationShare> shares = [
            SELECT Id, ParentId, UserOrGroupId, AccessLevel, RowCause
            FROM BusinessLicenseApplicationShare
            WHERE ParentId = :bla.Id
        ];
        System.assertEquals(1, shares.size(), 'A share record should have been created.');
        System.assertEquals(user.Id, shares[0].UserOrGroupId);
    }*/
}
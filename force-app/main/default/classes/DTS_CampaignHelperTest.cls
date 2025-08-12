/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Wed Jul 16 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Wed Jul 16 2025           Deep Desai                   Initial Version
 ***/

@isTest
private class DTS_CampaignHelperTest {

@IsTest
    static void testCreateCampaignWithMembersExistingCampaign() {
        // Create a test application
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

        // Create an existing campaign with the same name
        Campaign existingCampaign = new Campaign(
            Name = 'Test Campaign',
            Status = 'Planned',
            Type = 'Other',
            StartDate = Date.today(),
            DTS_Application__c = app.Id,
            IsActive = true
        );
        insert existingCampaign;

        // Create a test contact
        Contact testContact = new Contact(
            UID__c = 'dts_OwnersMails-TEST-001-ARN123',
            LastName = 'Test Owner',
            MailingStreet = '123 Test St',
            MailingCity = 'Testville',
            MailingState = 'ON',
            MailingPostalCode = 'T3S 1A1',
            Description = 'ARN: ARN123'
        );
        insert testContact;

        // Add the test contact to the existing campaign
        CampaignMember existingMember = new CampaignMember(
            CampaignId = existingCampaign.Id,
            ContactId = testContact.Id,
            Status = 'Sent'
        );
        insert existingMember;

        // Create a new parcel owner with the same UID as the existing contact
        DTS_ParcelOwnerService.DTS_ParcelOwner owner = new DTS_ParcelOwnerService.DTS_ParcelOwner();
        owner.objectId = 'TEST';
        owner.clientCode = '001';
        owner.arn = 'ARN123';
        owner.ownerName = 'Updated Name';
        owner.mailingStreet = '456 Updated St';
        owner.mailingCity = 'Updatedville';
        owner.mailingState = 'QC';
        owner.mailingPostalCode = 'H2B 2B2';

        List<DTS_ParcelOwnerService.DTS_ParcelOwner> owners = new List<DTS_ParcelOwnerService.DTS_ParcelOwner>{ owner };

        // Call the helper method
        Test.startTest();
        Id returnedCampaignId = DTS_CampaignHelper.createCampaignWithMembers('Test Campaign', owners, app.Id);
        Test.stopTest();

        // Assert that the existing campaign ID is returned
        System.assertEquals(existingCampaign.Id, returnedCampaignId, 'Should return the existing campaign ID');

        // Assert that the contact was updated
        Contact updatedContact = [SELECT Id, LastName, MailingStreet, MailingCity, MailingState, MailingPostalCode FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals(owner.ownerName, updatedContact.LastName, 'Contact LastName should be updated');
        System.assertEquals(owner.mailingStreet, updatedContact.MailingStreet, 'Contact MailingStreet should be updated');
        System.assertEquals(owner.mailingCity, updatedContact.MailingCity, 'Contact MailingCity should be updated');
        System.assertEquals(owner.mailingState, updatedContact.MailingState, 'Contact MailingState should be updated');
        System.assertEquals(owner.mailingPostalCode, updatedContact.MailingPostalCode, 'Contact MailingPostalCode should be updated');

        // Assert that no new campaign members were created
        List<CampaignMember> members = [SELECT Id FROM CampaignMember WHERE CampaignId = :existingCampaign.Id];
        System.assertEquals(1, members.size(), 'No new campaign members should be created');
    }

        @isTest
    static void testCreateCampaignWithMembersNewCampaign() {
        // Create a RegulatoryAuthorizationType
        RegulatoryAuthorizationType authType = new RegulatoryAuthorizationType(
            Name = 'Sample Type 2',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}'
        );
        insert authType;

        // Create a new BusinessLicenseApplication
        BusinessLicenseApplication app = new BusinessLicenseApplication(
            Category = 'Permit',
            AppliedDate = System.now(),
            LicenseTypeId = authType.Id,
            DTS_FileNumber__c = 'LIC-2025-0001'
        );
        insert app;

        // Provide new parcel owner not matching any existing Contact UID__c
        DTS_ParcelOwnerService.DTS_ParcelOwner owner = new DTS_ParcelOwnerService.DTS_ParcelOwner();
        owner.objectId = 'OBJ-NEW';
        owner.clientCode = 'NEWCL';
        owner.arn = 'ARN999';
        owner.ownerName = 'New Owner';
        owner.mailingStreet = '789 New St';
        owner.mailingCity = 'Newtown';
        owner.mailingState = 'BC';
        owner.mailingPostalCode = 'V1V 1V1';

        List<DTS_ParcelOwnerService.DTS_ParcelOwner> owners = new List<DTS_ParcelOwnerService.DTS_ParcelOwner>{ owner };

        // Call the helper method
        Test.startTest();
        Id returnedCampaignId = DTS_CampaignHelper.createCampaignWithMembers('New Campaign Name', owners, app.Id);
        Test.stopTest();

        // Assert new campaign was created
        Campaign newCampaign = [SELECT Id, Name FROM Campaign WHERE Id = :returnedCampaignId];
        System.assertEquals('New Campaign Name', newCampaign.Name);

        // Assert contact was created
        List<Contact> createdContacts = [SELECT Id, LastName FROM Contact WHERE UID__c LIKE 'dts_ownersmails-OBJ-NEW%' LIMIT 1];
        System.assertEquals(1, createdContacts.size(), 'New contact should be created');

        // Assert campaign member was added
        List<CampaignMember> newMembers = [SELECT Id FROM CampaignMember WHERE CampaignId = :newCampaign.Id];
        System.assertEquals(1, newMembers.size(), 'New campaign member should be added');
    }

}
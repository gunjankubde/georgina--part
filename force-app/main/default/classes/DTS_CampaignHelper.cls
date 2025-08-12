/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 07-22-2025
 * @last modified by  : MuniPaaS Corporation (AKM) 
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   07-22-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
public with sharing class DTS_CampaignHelper {
    
    public static Id createCampaignWithMembers(String campaignName, List<DTS_ParcelOwnerService.DTS_ParcelOwner> owners, Id applicationId) {
        Id campaignId;

        // 1. Try to find an existing campaign
        List<Campaign> existingCamps = [
            SELECT Id FROM Campaign WHERE Name = :campaignName LIMIT 1
        ];
        if (!existingCamps.isEmpty()) {
            campaignId = existingCamps[0].Id;
        } else {
            Campaign camp = new Campaign(
                Name = campaignName,
                Status = 'Planned',
                Type = 'Application Circulation',
                StartDate = Date.today(),
                DTS_Application__c = applicationId,
                IsActive = true
            );
            insert camp;
            campaignId = camp.Id;
        }

        // 2. Build a map to avoid duplicate Contacts by UID__c
        Map<String, Contact> uidToContact = new Map<String, Contact>();
        for (DTS_ParcelOwnerService.DTS_ParcelOwner owner : owners) {
            String uid = 'dts_OwnersMails-' + owner.objectId + '-' + owner.clientCode + '-' + owner.arn;
            if (!uidToContact.containsKey(uid)) {
                Contact c = new Contact(
                    UID__c = uid,
                    LastName = owner.ownerName != null ? owner.ownerName : 'Unknown Owner',
                    MailingStreet = owner.mailingStreet,
                    MailingCity = owner.mailingCity,
                    MailingState = owner.mailingState,
                    MailingPostalCode = owner.mailingPostalCode,
                    Description = 'ARN: ' + owner.arn
                );
                uidToContact.put(uid, c);
            }
        }

        // 3. Upsert unique Contacts
        List<Contact> uniqueContacts = uidToContact.values();
        upsert uniqueContacts UID__c;

        // 4. Build set of Contact Ids
        Set<Id> contactIds = new Set<Id>();
        for (Contact c : uniqueContacts) {
            contactIds.add(c.Id);
        }

        // 5. Avoid inserting duplicate CampaignMembers
        Set<Id> existingMemberContactIds = new Set<Id>();
        if (!contactIds.isEmpty()) {
            for (CampaignMember cm : [
                SELECT ContactId FROM CampaignMember
                WHERE CampaignId = :campaignId AND ContactId IN :contactIds
            ]) {
                existingMemberContactIds.add(cm.ContactId);
            }
        }

        // 6. Insert new CampaignMembers
        List<CampaignMember> membersToInsert = new List<CampaignMember>();
        for (Contact c : uniqueContacts) {
            if (!existingMemberContactIds.contains(c.Id)) {
                membersToInsert.add(new CampaignMember(
                    CampaignId = campaignId,
                    ContactId = c.Id,
                    Status = 'Planned',
                    DTS_Mailing_Label_Name__c = c.Description.substringAfter('ARN: ')
                ));
            }
        }

        if (!membersToInsert.isEmpty()) {
            insert membersToInsert;
        }

        return campaignId;
    }

}
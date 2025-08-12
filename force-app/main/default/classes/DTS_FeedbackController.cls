/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 07-21-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   07-19-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
public with sharing class DTS_FeedbackController {

    @AuraEnabled
    public static List<RegulatoryAuthorizationType> getDependentApplications() {
        return [
            SELECT Id, Name
            FROM RegulatoryAuthorizationType
        ];
    }

    @AuraEnabled
    public static List<DocumentChecklistItem> getChecklistItems(Id feedbackId) {
        if(string.isBlank(feedbackId)) return null;
        return [
            SELECT Id, Name, Status
            FROM DocumentChecklistItem
            WHERE DTS_Application_Feedback__c = :feedbackId
        ];
    }

    
    @AuraEnabled(cacheable=true)
    public static DTS_FeedbackFormApexObject loadFeedbackForm(Id feedbackId) {
        DTS_FeedbackFormApexObject dto = new DTS_FeedbackFormApexObject();

        if (String.isBlank(feedbackId)) {
            return dto;
        }

        DTS_Application_Feedback__c feedback = [
            SELECT Id, Feedback_Type__c, Feedback_Note__c, Requires_Resubmission__c, Send_Email_to_Recipient__c
            FROM DTS_Application_Feedback__c
            WHERE Id = :feedbackId
            LIMIT 1
        ];

        dto.sendEmailToClient = feedback.Send_Email_to_Recipient__c;
        dto.feedbackType = feedback.Feedback_Type__c;
        dto.feedbackNote = feedback.Feedback_Note__c;
        dto.requiresResubmission = feedback.Requires_Resubmission__c;

        dto.dciList = [
            SELECT Id, Name, Status
            FROM DocumentChecklistItem
            WHERE DTS_Application_Feedback__c = :feedbackId
        ];

        dto.aciList = [
            SELECT Id, Name, Status__c
            FROM DTS_Application_Checklist_Item__c
            WHERE Application_Feedback__c = :feedbackId
        ];

        return dto;
    }

    @AuraEnabled
    public static List<MP_LookupSearchResult> loadExistingDocumentChecklistItems(Id applicationId){
        try {
            List<MP_LookupSearchResult> existingDocumentChecklist = new List<MP_LookupSearchResult>();
            
            for(DocumentChecklistItem dci: [select id,name,status,(Select id from ContentDocumentLinks) from DocumentChecklistItem where ParentRecordId =: applicationId]){
                if(dci.ContentDocumentLinks != null && dci.ContentDocumentLinks.size() > 0){
                    existingDocumentChecklist.add(new MP_LookupSearchResult(
                        dci.Id, 
                        'DocumentChecklistItem', 
                        'utility:contract_doc', 
                        dci.name,
                        dci.name,
                        JSON.serialize(dci)
                    ));
                }
            }
            return existingDocumentChecklist;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Id saveFeedbackForm(string feedbackFrom, Id applicationId) {
        /*
        System.debug('DTS_FeedbackController saveFeedbackForm   ' + feedbackFrom);
        System.debug('DTS_FeedbackController saveFeedbackForm   ' + applicationId);
        try{
            DTS_FeedbackFormApexObject feedbackformApex = (DTS_FeedbackFormApexObject)JSON.deserialize(feedbackFrom, DTS_FeedbackFormApexObject.class);
            if (feedbackformApex == null || applicationId == null) {
                throw new AuraHandledException('Missing required data for saving feedback.');
            }

            System.debug('DTS_FeedbackController saveFeedbackForm   ' + feedbackformApex);

            DTS_Application_Feedback__c feedbackRecord;    
            if (feedbackformApex.applicationFeedbackId != null) {
                // UPDATE
                feedbackRecord.Feedback_Type__c = feedbackformApex.feedbackType;
                feedbackRecord.Feedback_Note__c = feedbackformApex.feedbackNote;
                feedbackRecord.Requires_Resubmission__c = feedbackformApex.requiresResubmission;
                feedbackRecord.Send_Email_to_Recipient__c = feedbackformApex.sendEmailToClient;
            } else {
                // CREATE
                feedbackRecord = new DTS_Application_Feedback__c(
                    Application__c = applicationId,
                    Feedback_Type__c = feedbackformApex.feedbackType,
                    Feedback_Note__c = feedbackformApex.feedbackNote,
                    Requires_Resubmission__c = feedbackformApex.requiresResubmission,
                    Send_Email_to_Recipient__c = feedbackformApex.sendEmailToClient
                );
            }

            upsert feedbackRecord;

            // Relate and insert new DCI entries (if no Id, assume new)
            List<DocumentChecklistItem> newDcis = new List<DocumentChecklistItem>();
            for (DocumentChecklistItem dci : feedbackformApex.dciList) {
                if (dci.Id == null) {
                    dci.DTS_Application_Feedback__c = feedbackRecord.Id;
                    dci.ParentRecordId = applicationId;
                    dci.Requirement_Level__c = 'Required';
                    newDcis.add(dci);
                }
            }
            if (!newDcis.isEmpty()) {
                insert newDcis;
            }

            // Relate and insert Existing DCI entries
            List<DocumentChecklistItem> updateDcis = new List<DocumentChecklistItem>();
            for (DocumentChecklistItem dci : feedbackformApex.existingDciList) {
                    dci.DTS_Application_Feedback__c = feedbackRecord.Id;
                    if(feedbackformApex.requiresResubmission){
                        dci.Status = 'Rejected';
                    }
                    updateDcis.add(dci);
            }
            update updateDcis;

            // Relate and insert new ACI entries
            List<DTS_Application_Checklist_Item__c> newAcis = new List<DTS_Application_Checklist_Item__c>();
            for (DTS_Application_Checklist_Item__c aci : feedbackformApex.aciList) {
                System.debug('DTS_FeedbackController saveFeedbackForm   aci   ' + aci);
                if (aci.Id == null) {
                    aci.Application_Feedback__c = feedbackRecord.Id;
                    aci.Parent_Application__c = applicationId;
                    newAcis.add(aci);
                }
            }
            if (!newAcis.isEmpty()) {
                insert newAcis;
            }

            return feedbackRecord.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }*/
        return null;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getFeedbackTypePicklistValues() {
        List<String> values = new List<String>();
        Schema.DescribeFieldResult fieldResult = DTS_Application_Feedback__c.Feedback_Type__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) values.add(entry.getValue());
        return values;
    }
    @AuraEnabled(cacheable=true)
    public static Map<String,String> getDocumentStatusPicklistValues() {
        Map<String,String> values = new  Map<String,String>();
        Schema.DescribeFieldResult fieldResult = DocumentChecklistItem.Status.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) values.put(entry.getValue(), entry.getLabel());
        return values;
    }
    @AuraEnabled(cacheable=true)
    public static Map<String,String> getDocumentRequirementPicklistValues() {
        Map<String,String> values = new  Map<String,String>();
        Schema.DescribeFieldResult fieldResult = DocumentChecklistItem.Requirement_Level__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) values.put(entry.getValue(), entry.getLabel());
        return values;
    }
    @AuraEnabled(cacheable=true)
    public static Map<String,String> getApplicationRequirementPicklistValues() {
        Map<String,String> values = new  Map<String,String>();
        Schema.DescribeFieldResult fieldResult = DTS_Application_Checklist_Item__c.Requirement_Level__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) values.put(entry.getValue(), entry.getLabel());
        return values;
    }

    @AuraEnabled(cacheable=true)
    public static List<DocumentChecklistItem> loadDocumentChecklistItems(Id applicationId){
        
        List<DocumentChecklistItem> existingChecklist = new List<DocumentChecklistItem>();
        List<DTS_Application_Checklist_Item__c> relatedApps = [SELECT Id, Parent_Application__c FROM DTS_Application_Checklist_Item__c WHERE Related_Application__c =: applicationId];

        List<Id> relatedAppIds = new List<Id>();
        relatedAppIds.add(applicationId);
        for(DTS_Application_Checklist_Item__c aci: relatedApps) relatedAppIds.add(aci.Parent_Application__c);

        for(DocumentChecklistItem dci: [SELECT Id, Name, ParentRecordId, Status, Requirement_Level__c, Instruction FROM DocumentChecklistItem WHERE ParentRecordId IN :relatedAppIds]) existingChecklist.add(dci);
        return existingChecklist;
    }

    @AuraEnabled(cacheable=true)
    public static List<DTS_Application_Checklist_Item__c> loadApplicationChecklistItems(Id applicationId){
        
        List<DTS_Application_Checklist_Item__c> existingChecklist = new List<DTS_Application_Checklist_Item__c>();

        List<DTS_Application_Checklist_Item__c> relatedApps = [SELECT Id, Parent_Application__c FROM DTS_Application_Checklist_Item__c WHERE Related_Application__c =: applicationId];

        List<Id> relatedAppIds = new List<Id>();
        relatedAppIds.add(applicationId);
        for(DTS_Application_Checklist_Item__c aci: relatedApps) relatedAppIds.add(aci.Parent_Application__c);

        for(DTS_Application_Checklist_Item__c dci: [SELECT Id, Regulatory_Authorization_Type_Name__c, Regulatory_Authorization_Type__c, Requirement_Level__c FROM DTS_Application_Checklist_Item__c WHERE Parent_Application__c IN :relatedAppIds]) existingChecklist.add(dci);
        return existingChecklist;
    }

    @AuraEnabled(cacheable=true)
    public static List<DocumentType> getDocumentTypes(String searchTerm, List<Id> selectedIds) {
        String term = '%' + searchTerm + '%';
        return [
            SELECT Id, MasterLabel
            FROM DocumentType
            WHERE MasterLabel LIKE :term
            AND Id NOT IN :selectedIds
            ORDER BY MasterLabel
            LIMIT 50
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<RegulatoryAuthorizationType> getApplicationTypes() {
        return [
            SELECT Id, Name
            FROM RegulatoryAuthorizationType
            ORDER BY Name
            LIMIT 100
        ];
    }

    @InvocableMethod(label='Upsert Items' description='Inserts or updates related')
    public static void upsertItemsFlow(List<ChecklistInput> inputs) {
        for (ChecklistInput input : inputs) {
            Id feedbackId = input.feedbackId;
            DTS_Application_Feedback__c af = [SELECT Id, Application__c, Requires_Resubmission__c FROM DTS_Application_Feedback__c WHERE Id =: feedbackId];
            Id applicationId = af.Application__c;

            if (feedbackId == null || applicationId == null )  continue; 

            List<DocumentChecklistItem> documentChecklistItems                  = input.documentChecklistItems;
            List<DTS_Application_Checklist_Item__c> applicationchecklistItems   = input.applicationchecklistItems;
            List<DTS_Feedback_Item__c> documentFeedbackItems                    = input.documentFeedbackItems;
            List<DTS_Feedback_Item__c> applicationFeedbackItems                 = input.applicationFeedbackItems;

            List<DocumentChecklistItem> insertDCIs                              = new List<DocumentChecklistItem>();
            List<DocumentChecklistItem> updateDCIs                              = new List<DocumentChecklistItem>();
            List<DTS_Application_Checklist_Item__c> insertACIs                  = new List<DTS_Application_Checklist_Item__c>();
            List<DTS_Application_Checklist_Item__c> updateACIs                  = new List<DTS_Application_Checklist_Item__c>();
            List<DTS_Feedback_Item__c> insertAFIs                               = new List<DTS_Feedback_Item__c>();
            List<DTS_Feedback_Item__c> insertDFIs                               = new List<DTS_Feedback_Item__c>();

            if (documentChecklistItems != null) {
                for (DocumentChecklistItem item : documentChecklistItems) {
                    DocumentChecklistItem newitem = new DocumentChecklistItem();
                    
                    newitem.Name                    = item.Name;
                    newitem.Requirement_Level__c    = item.Requirement_Level__c;
                    newitem.Status                  = item.Status;
                    newitem.ParentRecordId          = applicationId;
                    newitem.Id                      = item.Id;

                    if (item.Id == null) {
                        insertDCIs.add(newitem);
                    } else {
                        newitem.Status              = (af.Requires_Resubmission__c == true) ? 'Rejected' : item.Status;
                        updateDCIs.add(newitem);
                    }
                }
            }

            if (applicationchecklistItems != null) {
                for (DTS_Application_Checklist_Item__c item : applicationchecklistItems) {
                    DTS_Application_Checklist_Item__c newitem = new DTS_Application_Checklist_Item__c();

                    newitem.Requirement_Level__c    = item.Requirement_Level__c;
                    newitem.Id                      = item.Id;

                    if (item.Id == null) {
                        newitem.Regulatory_Authorization_Type__c = item.Regulatory_Authorization_Type__c;
                        newitem.Parent_Application__c   = applicationId;
                        insertACIs.add(newitem);
                    } else {
                        updateACIs.add(newitem);
                    }
                }
            }

            if (!insertDCIs.isEmpty()) insert insertDCIs;
            if (!updateDCIs.isEmpty()) update updateDCIs;
            if (!insertACIs.isEmpty()) insert insertACIs;
            if (!updateACIs.isEmpty()) update updateACIs;

            if (documentFeedbackItems != null) {
                Map<String, Id> dcisMap = new Map<String, Id>();
                for (DocumentChecklistItem dci : [SELECT Id, Name FROM DocumentChecklistItem WHERE ParentRecordId =: applicationId]) dcisMap.put(dci.Name, dci.Id);
                Id feedbackRecordTypeId = Schema.SObjectType.DTS_Feedback_Item__c.getRecordTypeInfosByDeveloperName().get('Document_Feedback').getRecordTypeId();
                for (DTS_Feedback_Item__c item : documentFeedbackItems) {
                    DTS_Feedback_Item__c newitem = new DTS_Feedback_Item__c();
                    newitem.Comments__c             = item.Comments__c;
                    newitem.DocumentName__c         = item.DocumentName__c;
                    newitem.Document__c             = dcisMap.get(item.DocumentName__c);
                    newitem.Feedback__c             = feedbackId;
                    newitem.RecordTypeId            = feedbackRecordTypeId;
                    insertDFIs.add(newitem);
                } 
            }
            
            if (applicationFeedbackItems != null) {
                Map<String, Id> dcisMap = new Map<String, Id>();
                for (DTS_Application_Checklist_Item__c aci : [SELECT Id, Regulatory_Authorization_Type_Name__c FROM DTS_Application_Checklist_Item__c WHERE Parent_Application__c =: applicationId]) dcisMap.put(aci.Regulatory_Authorization_Type_Name__c, aci.Id);
                Id feedbackRecordTypeId = Schema.SObjectType.DTS_Feedback_Item__c.getRecordTypeInfosByDeveloperName().get('Application_Feedback').getRecordTypeId();
                for (DTS_Feedback_Item__c item : applicationFeedbackItems) {
                    system.debug(item);
                    DTS_Feedback_Item__c newitem = new DTS_Feedback_Item__c();
                    newitem.Comments__c             = item.Comments__c;
                    newitem.Application__c          = dcisMap.get(item.DocumentName__c);
                    newitem.Feedback__c             = feedbackId;
                    newitem.RecordTypeId            = feedbackRecordTypeId;
                    insertAFIs.add(newitem);
                } 
            }


            if (!insertDFIs.isEmpty()) insert insertDFIs;
            if (!insertAFIs.isEmpty()) insert insertAFIs;
        }
    }

    public class ChecklistInput {
        @InvocableVariable public Id                                        feedbackId;
        @InvocableVariable public List<DocumentChecklistItem>               documentChecklistItems;
        @InvocableVariable public List<DTS_Application_Checklist_Item__c>   applicationchecklistItems;
        @InvocableVariable public List<DTS_Feedback_Item__c>                documentFeedbackItems;
        @InvocableVariable public List<DTS_Feedback_Item__c>                applicationFeedbackItems;
    }
}
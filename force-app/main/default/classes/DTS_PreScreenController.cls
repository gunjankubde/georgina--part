/**
 * 
 * Copyright (c) 2022, MuniPaaS Corporation, All rights reserved.
 * 
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions 
 * are met:
 * 
 *  - Redistributions of source code must retain the above copyright 
 *    notice, this list of conditions and the following disclaimer.
 *  - Redistributions in binary form must reproduce the above copyright 
 *    notice, this list of conditions and the following disclaimer in 
 *    the documentation and/or other materials provided with the 
 *    distribution.
 *  - Neither the name of MuniPaaS Corporation nor the names of its 
 *    contributors may be used to endorse or promote products derived 
 *    from this software without specific prior written permission.
 * 
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS 
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT 
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR 
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT 
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, 
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT 
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, 
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY 
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT 
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE 
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 * 
 * @description       : 
 * @author            : Manjot Singh
 * @group             : 
 * @last modified on  : 16-05-2025
 * @last modified by  : Manjot Singh
 * Modifications Log 
 * Ver   Date         Author         Modification
 * 1.0   16-05-2025   Manjot Singh   Initial Version
**/
public with sharing class DTS_PreScreenController {
    @AuraEnabled
    public static List<ChildApplication> getChildApplicationList(String applicationId){
        system.debug('Test#'+applicationId);
        try {
             List<ChildApplication> applications = new List<ChildApplication>();
             List<Id> relatedApplicationIds = new List<Id>();
             List<Id> participantIds = new List<Id>();
             //Check participants on Project parent applications
             List<User> us = [select id,contactId from User where id =: UserInfo.getUserId()];
             List<BusinessLicenseApplication> bla = [select id,LicenseTypeId from BusinessLicenseApplication where id =: applicationId and LicenseType.Name = 'Project'];
             if(bla.size() > 0){
                List<DTS_Application_Checklist_Item__c> childApplication = [select id,Related_Application__c,DTS_Is_ParentApplication__c,Parent_Application__c from DTS_Application_Checklist_Item__c where Parent_Application__c =: applicationId and DTS_Is_ParentApplication__c = true];
                if(childApplication.size() > 0){
                    for(PublicApplicationParticipant participant : [select id from PublicApplicationParticipant where ApplicationId =: childApplication[0].Related_Application__c and ParticipantId =: us[0].contactId]){
                        participantIds.add(participant.id);
                    }  
                }
            }
            //if on Project parent application, check on application
            if(participantIds.size() == 0){
                for(PublicApplicationParticipant participant : [select id from PublicApplicationParticipant where ApplicationId =: applicationId and ParticipantId =: us[0].contactId]){
                    participantIds.add(participant.id);
                }
            }
             
            List<DTS_Application_Checklist_Item__c> applicationChecklist = [Select id,Regulatory_Authorization_Type__r.Name, Regulatory_Authorization_Type__r.Description,
                                                                            Related_Application__r.Status, Related_Application__r.MP_Resume_Application_Link__c,   
                                                                            Related_Application__r.DTS_Intake_Complete__c,Related_Application__r.DTS_FileNumber__c,
                                                                            Assigned_Participant__r.Participant.Name,Requirement_Level__c
                                                                            from DTS_Application_Checklist_Item__c where Parent_Application__c =: applicationId ];
            for(DTS_Application_Checklist_Item__c item : applicationChecklist){
                relatedApplicationIds.add(item.Related_Application__c);
            }
            Map<Id,BusinessLicenseApplication> relatedApplicationMap = new Map<Id, BusinessLicenseApplication>([select id,(select id from DocumentChecklistItemPR),(select id from Application_Checklist_Items__r)  from businessLicenseApplication where id =: relatedApplicationIds]);
            for(DTS_Application_Checklist_Item__c item : applicationChecklist){
                
                ChildApplication application = new ChildApplication(item, participantIds);
                system.debug(JSON.serialize(application));
                if(application.relatedApplicationId == null){
                    applications.add(application);
                    continue;
                }
                BusinessLicenseApplication relatedApp = relatedApplicationMap.get(application.relatedApplicationId);
                if(relatedApp == null){
                    continue;
                }
                application.childApplicationPresent = relatedApp.Application_Checklist_Items__r != null ? relatedApp.Application_Checklist_Items__r.size()>0 : false;
                application.childDocumentsPresent= relatedApp.DocumentChecklistItemPR != null  ? relatedApp.DocumentChecklistItemPR.size()>0 : false;
                
                applications.add(application);
            }
            
            system.debug(JSON.serialize(applications));
            return applications;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<DocumentChecklist> getDocumentCheckList(String applicationId){
        system.debug('Test#'+applicationId);
        try {
             List<DocumentChecklist> documentChecklist = new List<DocumentChecklist>();
             List<DocumentChecklistItem> documentChecklistItems = [Select id,Name,status,instruction,Requirement_Level__c,DTS_Application_Check_File_Pertains_To__r.Regulatory_Authorization_Type__r.DTS_File_Types_Extension__c,
                                                                (SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.FileExtension FROM ContentDocumentLinks) 
                                                            from DocumentChecklistItem where ParentRecordId =: applicationId];
             System.debug('Test#'+ JSON.serialize(documentChecklistItems));
             for(DocumentChecklistItem item : documentChecklistItems){ 
                String docuId;
                for (ContentDocumentLink link : item.ContentDocumentLinks) {
                    docuId = link.ContentDocumentId;
                }
                DocumentChecklist docu = new DocumentChecklist(item.id, item.Name, item.Status, docuId,item.instruction,item.Requirement_Level__c, item.DTS_Application_Check_File_Pertains_To__r.Regulatory_Authorization_Type__r.DTS_File_Types_Extension__c);
                
                system.debug(JSON.serialize(docu));
                documentChecklist.add(docu);
            }
            system.debug(JSON.serialize(documentChecklist));
            return documentChecklist;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Businesslicenseapplication> searchApplications(String searchKey, String regAuthType) {
        return [
            SELECT Id, DTS_FileNumber__c 
                FROM Businesslicenseapplication 
            WHERE DTS_FileNumber__c LIKE :('%' + searchKey + '%') 
                and DTS_FileNumber__c != null and LicenseType.Name = :regAuthType 
            LIMIT 10
        ];
    }

    @AuraEnabled
    public static void linkApplication(String applicationChecklistId, string applicationId) {
        List<DTS_Application_Checklist_Item__c> checklist = [select id from DTS_Application_Checklist_Item__c where id =: applicationChecklistId];
        if(checklist.size() > 0){
            checklist[0].Related_Application__c = applicationId;
            update checklist;
        }

    }

    @AuraEnabled
    public static BusinessLicenseApplication getApplication(String applicationId){
        system.debug('Test#'+applicationId);
        try {
             List<BusinessLicenseApplication> license = [Select id,Name,status,DTS_Intake_Complete__c,LicenseType.Name from BusinessLicenseApplication where id =: applicationId];
             return license[0];
             
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void setApplicationSubmitted(String applicationId){
        system.debug('Test#'+applicationId);
        try {

             List<BusinessLicenseApplication> proj = [Select id,Name,status,DTS_Submission_Number__c from BusinessLicenseApplication where id =: applicationId];
             proj[0].DTS_Submission_Number__c = proj[0].DTS_Submission_Number__c != null ? proj[0].DTS_Submission_Number__c + 1 : 1;
             if(proj[0].status == 'Draft' || proj[0].status.tolowercase().contains('revision')){
                proj[0].status = 'Submitted';
                
             }
             update proj[0];
             
             List<BusinessLicenseApplication> childApplication = [select id,status,DTS_Submission_Number__c from BusinessLicenseApplication where id in (select Related_Application__c from DTS_Application_Checklist_Item__c where Parent_Application__c =: applicationId)];
             for(BusinessLicenseApplication childApp: childApplication){
                if(childApp.status == 'Draft'|| childApp.status.tolowercase().contains('revision')){
                    childApp.status = 'Submitted';
                    childApp.DTS_Submission_Number__c = childApp.DTS_Submission_Number__c != null ? childApp.DTS_Submission_Number__c + 1 : 1;
                }
             }
             update childApplication;
             
             List<DocumentChecklistItem> checklistItem = [select id,(Select id from ContentDocumentLinks) from DocumentChecklistItem where ParentRecordId =: applicationId and Status = 'New'];
             for(DocumentChecklistItem item: checklistItem){
                if(item.ContentDocumentLinks != null && item.ContentDocumentLinks.size() > 0){
                    item.status = 'Submitted';
                }
             }
             update checklistItem;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class ChildApplication{
        @AuraEnabled
        public String applicationType;
        @AuraEnabled
        public String status;
        @AuraEnabled
        public String licenseDescription;
        @AuraEnabled
        public String resumeLink;
        @AuraEnabled
        public String checkListItemId;
        @AuraEnabled
        public String relatedApplicationId;
        @AuraEnabled
        public Boolean intakeComplete;
        @AuraEnabled
        public Boolean childApplicationPresent;
        @AuraEnabled
        public Boolean childDocumentsPresent;
        @AuraEnabled
        public String fileNumber;
        @AuraEnabled
        public Boolean isRequired;
        @AuraEnabled
        public Boolean isAssignedToYou;
        @AuraEnabled
        public String assignedtoUserName;
        public ChildApplication(DTS_Application_Checklist_Item__c item, List<Id> participantIds){
            system.debug('Test#'+participantIds);
            this.applicationType = item.Regulatory_Authorization_Type__r.Name;
            this.status = item.Related_Application__r.Status == null ? 'New' : item.Related_Application__r.Status;
            this.resumeLink = item.Related_Application__r.MP_Resume_Application_Link__c;
            this.checkListItemId = item.Id;
            this.relatedApplicationId = item.Related_Application__c;
            this.intakeComplete = item.Related_Application__r.DTS_Intake_Complete__c;
            this.fileNumber = item.Related_Application__r.DTS_FileNumber__c;
            this.isRequired = item.Requirement_Level__c == 'Required' ? true : false;
            this.isAssignedToYou = item.Assigned_Participant__c != null ? participantIds.contains(item.Assigned_Participant__c) : true; // if assigned or participantid is null this will return true
            this.assignedtoUserName = item.Assigned_Participant__c == null ? null : item.Assigned_Participant__r.Participant.Name;
        }
    }

    public class DocumentChecklist{
        @AuraEnabled
        public String documentName;
        @AuraEnabled
        public String status;
        @AuraEnabled
        public String documentChecklistId;
        @AuraEnabled
        public String documentId;
        @AuraEnabled
        public String description;
        @AuraEnabled
        public Boolean isRequired;
        @AuraEnabled
        public String acceptedFileTypes;
        public DocumentChecklist(String documentChecklistId, String documentName, String status, String documentId,String instruction, String required, String requiredFileTypes){
            this.documentName = documentName;
            this.status = status;
            this.documentChecklistId = documentChecklistId;
            this.documentId = documentId;
            this.description = instruction;
            this.isRequired = required == 'Required';
            System.debug('File#'+requiredFileTypes);
            this.acceptedFileTypes = String.isBlank(requiredFileTypes) ? 'pdf' : requiredFileTypes;
        }
    }
}
/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Fri Jun 06 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Fri Jun 06 2025           Deep Desai                   Initial Version
 ***/

public class DTS_FeedbackFormApexObject {
    @AuraEnabled
    public String feedbackType;
    
    @AuraEnabled
    public String feedbackNote;
    
    @AuraEnabled
    public Boolean requiresResubmission;
    
    @AuraEnabled
    public Boolean sendEmailToClient;

    @AuraEnabled
    public Id applicationId; // For Add Mode
    @AuraEnabled
    public Id applicationFeedbackId; // For Edit Mode

    @AuraEnabled
    public List<DocumentChecklistItem> dciList;

    @AuraEnabled
    public List<DocumentChecklistItem> existingDciList;

    @AuraEnabled
    public List<DTS_Application_Checklist_Item__c> aciList;
}
/**
 * @description       : Returns open milestone info for a given BusinessLicenseApplication
 * @author            : MuniPaaS Corporation
 * @last modified on  : 2025-06-02
 * @last modified by  : Deep Desai
 * Ver   Date         Author        Modification
 * 1.0   2025-06-02   Deep Desai    Initial Version
 **/
public with sharing class DTS_ApplicationMilestoneController {

    @AuraEnabled(cacheable=true)
    public static List<milestoneWrapper> getAllMilestones(Id applicationId) {
        List<milestoneWrapper> result = new List<milestoneWrapper>();

        if (String.isBlank(applicationId)) return result;

        List<DTS_Application_Milestone__c> milestones = [
            SELECT Id,
                   Milestone_Start_Stage__c,
                   Milestone_End_Stage__c,
                   Stage_Due_Date__c,
                   Actual_Completion_Date__c,
                   Application_Timeframe__r.To_Application_Stage__c,
                   Application_Timeframe__r.Regulatory_Authorization_Type__r.Name,
                   Application_Timeframe__r.No_of_Days__c,
                   Days_Remaining__c
            FROM DTS_Application_Milestone__c
            WHERE Application__c = :applicationId
            ORDER BY CreatedDate DESC
        ];

        for (DTS_Application_Milestone__c m : milestones) {
            milestoneWrapper entry = new milestoneWrapper();

            entry.Id = m.Id;
            entry.fromStage = m.Milestone_Start_Stage__c;
            entry.toStage = m.Application_Timeframe__r?.To_Application_Stage__c;
            entry.authType = m.Application_Timeframe__r?.Regulatory_Authorization_Type__r?.Name;
            entry.dueDate = String.valueOf(m.Stage_Due_Date__c);
            entry.actualCompletionDate = m.Actual_Completion_Date__c;

            Integer totalDays = m.Application_Timeframe__r?.No_of_Days__c != null
                                ? Integer.valueOf(m.Application_Timeframe__r.No_of_Days__c)
                                : null;

            Integer remaining =  m.Days_Remaining__c != null ? Integer.valueOf(m.Days_Remaining__c) : null; 
            entry.totalDays = totalDays;
            entry.dayCount = remaining;
            entry.status = (remaining != null && remaining < 0) ? 'Overdue' : 'In Progress';

            result.add(entry);
        }

        return result;
    }

    public class milestoneWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String fromStage;
        @AuraEnabled public String toStage;
        @AuraEnabled public String authType;
        @AuraEnabled public String dueDate;
        @AuraEnabled public Date actualCompletionDate;
        @AuraEnabled public Integer totalDays;
        @AuraEnabled public Integer dayCount;
        @AuraEnabled public String status;
    }

}
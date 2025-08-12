/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Mon Jun 02 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Mon Jun 02 2025           Deep Desai                   Initial Version
 ***/
public without sharing class DTS_MilestoneCalculator {

    public static void evaluateMilestones(List<BusinessLicenseApplication> updatedApplications) {
        if (updatedApplications == null || updatedApplications.isEmpty()) return;

        Set<Id> applicationIds = new Set<Id>();
        Set<Id> regTypeIds = new Set<Id>();
        Map<Id, BusinessLicenseApplication> appMap = new Map<Id, BusinessLicenseApplication>();

        for (BusinessLicenseApplication app : updatedApplications) {
            applicationIds.add(app.Id);
            appMap.put(app.Id, app);
            if (app.LicenseTypeId != null) {
                regTypeIds.add(app.LicenseTypeId);
            }
        }

        // Get all relevant timeframe definitions
        Map<Id, List<DTS_Application_Timeframe_Definition__c>> rulesByRegType = new Map<Id, List<DTS_Application_Timeframe_Definition__c>>();
        for (DTS_Application_Timeframe_Definition__c rule : [
            SELECT Id, Regulatory_Authorization_Type__c, From_Application_Stage__c, To_Application_Stage__c, No_of_Days__c
            FROM DTS_Application_Timeframe_Definition__c
            WHERE Regulatory_Authorization_Type__c IN :regTypeIds
        ]) {
            if (!rulesByRegType.containsKey(rule.Regulatory_Authorization_Type__c)) {
                rulesByRegType.put(rule.Regulatory_Authorization_Type__c, new List<DTS_Application_Timeframe_Definition__c>());
            }
            rulesByRegType.get(rule.Regulatory_Authorization_Type__c).add(rule);
        }

        // Get all open milestones
        Map<Id, List<DTS_Application_Milestone__c>> openMilestonesByApp = new Map<Id, List<DTS_Application_Milestone__c>>();
        for (DTS_Application_Milestone__c m : [
            SELECT Id, Application__c, Application_Timeframe__c, Milestone_Start_Stage__c,
                   Stage_Due_Date__c, Milestone_End_Stage__c, Actual_Completion_Date__c
            FROM DTS_Application_Milestone__c
            WHERE Application__c IN :applicationIds
              AND Actual_Completion_Date__c = NULL
        ]) {
            if (!openMilestonesByApp.containsKey(m.Application__c)) {
                openMilestonesByApp.put(m.Application__c, new List<DTS_Application_Milestone__c>());
            }
            openMilestonesByApp.get(m.Application__c).add(m);
        }

        List<DTS_Application_Milestone__c> milestonesToInsert = new List<DTS_Application_Milestone__c>();
        List<DTS_Application_Milestone__c> milestonesToUpdate = new List<DTS_Application_Milestone__c>();

        for (BusinessLicenseApplication app : updatedApplications) {
            if (String.isBlank(app.Status) || app.LicenseTypeId == null) continue;

            String statusNormalized = app.Status.trim().toLowerCase();
            List<DTS_Application_Timeframe_Definition__c> rules = rulesByRegType.get(app.LicenseTypeId);
            if (rules == null) continue;

            for (DTS_Application_Timeframe_Definition__c rule : rules) {
                // --- Insert Milestone when From_Stage is matched ---
                if (!String.isBlank(rule.From_Application_Stage__c)) {
                    List<String> fromStages = splitAndNormalize(rule.From_Application_Stage__c);

                    Boolean alreadyExists = false;
                    if (app.Id != null && rule.Id != null) {
                            alreadyExists = [SELECT COUNT()
                                                FROM DTS_Application_Milestone__c
                                                WHERE Application__c = :app.Id
                                                    AND Application_Timeframe__c = :rule.Id
                                                    AND Actual_Completion_Date__c = NULL] > 0;
                    }


                    if (!alreadyExists && fromStages.contains(statusNormalized)) {
                        Integer days = rule.No_of_Days__c != null ? rule.No_of_Days__c.intValue() : 0;
                        milestonesToInsert.add(new DTS_Application_Milestone__c(
                            Application__c = app.Id,
                            Application_Timeframe__c = rule.Id,
                            Milestone_Start_Stage__c = app.Status,
                            Stage_Due_Date__c = Date.today().addDays(days)
                        ));
                    }
                }

                // --- Update Milestone when To_Stage is matched ---
                if (!String.isBlank(rule.To_Application_Stage__c)) {
                    List<String> toStages = splitAndNormalize(rule.To_Application_Stage__c);

                    if (toStages.contains(statusNormalized) && openMilestonesByApp.containsKey(app.Id)) {
                        for (DTS_Application_Milestone__c openM : openMilestonesByApp.get(app.Id)) {
                            if (openM.Application_Timeframe__c == rule.Id &&
                                openM.Actual_Completion_Date__c == null) {
                                openM.Milestone_End_Stage__c = app.Status;
                                openM.Actual_Completion_Date__c = Date.today();
                                milestonesToUpdate.add(openM);
                            }
                        }
                    }
                }
            }
        }

        System.debug('>>> Total milestones to insert: ' + milestonesToInsert.size());
        if (!milestonesToInsert.isEmpty()) {
            insert milestonesToInsert;
        }

        if (!milestonesToUpdate.isEmpty()) {
            update milestonesToUpdate;
        }
    }

    private static List<String> splitAndNormalize(String input) {
        List<String> result = new List<String>();
        for (String val : input.split(',')) {
            if (!String.isBlank(val)) {
                result.add(val.trim().toLowerCase());
            }
        }
        return result;
    }
}
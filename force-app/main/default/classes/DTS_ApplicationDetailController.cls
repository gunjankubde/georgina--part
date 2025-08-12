/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 05-31-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   05-31-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
public with sharing class DTS_ApplicationDetailController {
    @AuraEnabled(cacheable=true)
    public static Map<String, List<DTS_ApplicationDetail__c>> getGroupedAnswers(Id appId) {
        List<DTS_ApplicationDetail__c> answers = [
            SELECT Id, Name, Data_Type__c, Question_Asked__c, Section__c, Section_Order__c, Order__c,
                   Answer__c, Answer_Boolean__c, Answer_Date__c, Answer_Date_Time__c,
                   Answer_Long__c, Answer_Number__c, Answer_Text__c
            FROM DTS_ApplicationDetail__c
            WHERE Application__c = :appId
            ORDER BY Section_Order__c, Order__c
        ];

        Map<String, List<DTS_ApplicationDetail__c>> grouped = new Map<String, List<DTS_ApplicationDetail__c>>();
        for (DTS_ApplicationDetail__c ans : answers) {
            String section = ans.Section__c != null ? ans.Section__c : 'General';
            if (!grouped.containsKey(section)) {
                grouped.put(section, new List<DTS_ApplicationDetail__c>());
            }
            grouped.get(section).add(ans);
        }
        return grouped;
    }
}
/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Tue May 13 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Tue May 13 2025           Deep Desai                   Initial Version
 ***/
public with sharing class MP_ApplicationDetails {
    @AuraEnabled(cacheable=true)
    public static List<DTS_ApplicationDetail__c> getApplicationDetails(Id applicationId) {
        return [
            SELECT Id, Order__c, Data_Type__c, Question_Asked__c, Answer__c,
                    Answer_Boolean__c, Answer_Date__c, Answer_Date_Time__c, 
                    Answer_Long__c, Answer_Number__c,Answer_Text__c,
                    Section__c, Section_Order__c 
            FROM DTS_ApplicationDetail__c 
            WHERE Application__c = :applicationId 
            ORDER BY Section_Order__c ASC, Order__c ASC
        ];
    }
}
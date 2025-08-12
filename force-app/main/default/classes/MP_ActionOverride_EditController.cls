/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 01-21-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                 Modification
 * 1.0   08-02-2024   MuniPaaS Corporation   Initial Version
**/
public class MP_ActionOverride_EditController {

    @AuraEnabled
    public static MP_ActionOverride_FlowMap__mdt getEditButtons(String objectName) {
        try {
            List<MP_ActionOverride_FlowMap__mdt> results = [
                SELECT MasterLabel, Flow_Name__c, Object_API_Name__c 
                FROM MP_ActionOverride_FlowMap__mdt 
                WHERE Object_API_Name__c = :objectName 
                LIMIT 1
            ];
            if (results.isEmpty()) {
                throw new AuraHandledException('No custom metadata found for the specified object name: ' + objectName);
            }
            return null;
        } catch (AuraHandledException e) {
            throw e; // Re-throw handled exceptions
        } 
    }
}
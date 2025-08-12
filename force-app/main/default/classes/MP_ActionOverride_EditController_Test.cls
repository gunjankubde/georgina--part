/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 01-07-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   01-07-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
@isTest
public class MP_ActionOverride_EditController_Test {

    @isTest
    static void testGetEditButtons() {
        Test.startTest();
        MP_ActionOverride_FlowMap__mdt result = MP_ActionOverride_EditController.getEditButtons('MPS_Work_Template__c');
        Test.stopTest();
        System.assertEquals('MPS_Work_Template__c', result.Object_API_Name__c, 'Object API Name should match');
    }

    @isTest
    static void testGetEditButtons_Exception() {
        Test.startTest();
        try {
            MP_ActionOverride_EditController.getEditButtons('InvalidObject');
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Script-thrown exception'), 'Exception message should indicate no data found' + e.getMessage());
        }
        Test.stopTest();
    }
    
}
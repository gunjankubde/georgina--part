/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-01-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log
 * Ver   Date         Author                 Modification
 * 1.0   04-01-2024   MuniPaaS Corporation   Initial Version
**/
@isTest
public class MP_COM_FieldSelectorControllerTest {
    @isTest
    public static void doTest() {
        MP_COM_FieldSelectorController.getObjectFields('Account');
    }
}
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
public with sharing class MP_COM_FieldPickerControllerTest {
    private final static String TEST_OBJECT_TYPE_LEAD = 'Lead';
    private final static String TEST_OBJECT_PICKLIST_FIELD = 'LeadSource';

    @isTest
    public static void testGetPicklistValues() {
        List<MP_COM_FieldPickerController.Member> memberList = MP_COM_FieldPickerController.getPicklistValues(TEST_OBJECT_TYPE_LEAD, TEST_OBJECT_PICKLIST_FIELD);
        System.assertNotEquals(memberList, null);
    }

    @isTest
    public static void testGetObjects() {
        List<MP_COM_FieldPickerController.Member> memberList = MP_COM_FieldPickerController.getObjects(new List<String>{
                TEST_OBJECT_TYPE_LEAD
        });
        System.assertEquals(1, memberList.size());
        System.assertEquals(TEST_OBJECT_TYPE_LEAD, memberList[0].value);
        memberList = MP_COM_FieldPickerController.getObjects(null);
        System.assertEquals(true, memberList.size() > 1);
    }
}
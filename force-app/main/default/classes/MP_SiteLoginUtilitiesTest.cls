/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 01-22-2025
 * @last modified by  : MuniPaaS Corporation (AKM) 
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   01-22-2025   MuniPaaS Corporation (AKM)   Initial Version
**/

@isTest
private class MP_SiteLoginUtilitiesTest {	
	static testMethod void testGetRecordTypeId() {
		System.assertNotEquals(null, MP_SiteLoginUtilities.getRecordTypeId('Account', 'Business'));
	}
    
    static testMethod void 	getMunipaasSettingStringsByCategoryTest() {
        MP_SiteLoginUtilities.getMunipaasSettingStringsByCategory('Test');
    }
}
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
public class MP_SiteLoginUtilities {

	/**
	 * Given an SObject name and Record Type name, return the Record Type's Id.
	 */
    @AuraEnabled( cacheable=true ) 
	public static Id getRecordTypeId(String sObjectType, String recordType) {
        Id retVal;
		for (RecordType rt : [Select Id, DeveloperName, Name, sObjectType FROM RecordType WHERE IsActive = true AND (DeveloperName = :recordType OR Name = :recordType) AND sObjectType = :sObjectType]) {
			retVal = rt.Id;
		}
		return retVal;
	}

	public static String getMunipaasSettingStringByName(String s) {
        String str = null;
        for ( MuniPaaS_Setting__mdt ms : [SELECT Text_Value__c, Number_Value__c FROM MuniPaaS_Setting__mdt WHERE DeveloperName = :s LIMIT 1]) {
			str = String.valueOf(ms.Number_Value__c);
            if (ms.Text_Value__c != null) {
                str = ms.Text_Value__c;
            }
        }
        return str;
    }

	public static List<String> getMunipaasSettingStringsByCategory(String category ) {
        List<String> str = new List<String>();
        for ( MuniPaaS_Setting__mdt ms : [SELECT Text_Value__c FROM MuniPaaS_Setting__mdt WHERE Category__c = :category]) 
            str.add(ms.Text_Value__c);
        return str;
    }

}
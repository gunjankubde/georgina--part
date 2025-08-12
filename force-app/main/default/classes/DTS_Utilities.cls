/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Thu May 01 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Thu May 01 2025           Deep Desai                   Initial Version
 ***/
public class DTS_Utilities {

    @AuraEnabled( cacheable=true ) 
    public static List<MuniPaaS_Setting__mdt> getMunipaasSettingsByCategory(String category ) {
        List<MuniPaaS_Setting__mdt> ret = [SELECT DeveloperName,Label, Key__c, Text_Value__c, Text_Value_Long__c, Number_Value__c FROM MuniPaaS_Setting__mdt WHERE Category__c = :category];
        return ret;
    }

    public static Map<String,MuniPaaS_Setting__mdt> getMunipaasSettingsMapByCategory(String category ) {        
        
        List<MuniPaaS_Setting__mdt> oo = new List<MuniPaaS_Setting__mdt>();
        Map<String,MuniPaaS_Setting__mdt> result = new Map<String,MuniPaaS_Setting__mdt>();
        if (category == '') {
            oo = [SELECT Key__c, Text_Value__c, Text_Value_Long__c, Number_Value__c FROM MuniPaaS_Setting__mdt WHERE Category__c != 'Private'];
        } else {
            oo = [SELECT Key__c, Text_Value__c, Text_Value_Long__c, Number_Value__c FROM MuniPaaS_Setting__mdt WHERE Category__c = :category];
        }
        for (MuniPaaS_Setting__mdt o  : oo) 
            result.put(o.Key__c, o);
        
        return result;
    }

    @AuraEnabled
    public static List<RegulatoryAuthorizationType> getRegulatoryAuthorizationType(String type ) {        
        
        return [SELECT Id, DTS_Omniscript_API_Name__c FROM RegulatoryAuthorizationType WHERE Name = :type];
    }

    @AuraEnabled(cacheable=true) 
    public static MP_Environment__c getEnvironmentSettings(){
        return MP_Environment__c.getOrgDefaults();
    }
    @AuraEnabled(cacheable=true) 
    public static Organization getOrganization(){
        return [Select o.Street, o.State, o.PostalCode, o.Phone, o.Name,  o.Country, o.City From Organization o LIMIT 1];
    }

    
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

    public static Map<String,String> getRecordTypeNameMap(String sObjectType, List<String> recordTypeNames) {
        Id retVal;
        Map<String,String> recordTypeMap = new Map<String,String>();
		for (RecordType rt : [Select Id, DeveloperName, Name, sObjectType FROM RecordType WHERE IsActive = true AND DeveloperName = :recordTypeNames AND sObjectType = :sObjectType]) {
			retVal = rt.Id;
            recordTypeMap.put(rt.DeveloperName, rt.Id);
		}
		return recordTypeMap;
	}

    public static Map<String,String> getAuthorizationTypeRecordTypeMap(List<String> authTypeNames){
        List<RegulatoryAuthorizationType> authorizationTypeList = [Select id,name, DTS_Application_RecordType_Name__c from RegulatoryAuthorizationType where name =: authTypeNames];
        
        List<String> recordTypeNames = new List<String>();
        Map<String,String> authMap = new Map<String,String>();

        for(RegulatoryAuthorizationType authType: authorizationTypeList){
            recordTypeNames.add(authType.DTS_Application_RecordType_Name__c);
            authMap.put(authType.Name, authType.DTS_Application_RecordType_Name__c);
        }

        Map<String,String> recordTypeName = getRecordTypeNameMap('BusinessLicenseApplication', recordTypeNames);
        Map<String,String> authTypeRecordIdMap = new Map<String,String>();

        for(String authName: authMap.keySet()){
            authTypeRecordIdMap.put(authName,recordTypeName.get(authName));
        }
        return authTypeRecordIdMap;
    }

    public static Map<String,DTS_Application_Checklist_Item__c> getExistingPermitMap(list<String> permitNames, Id applicationId){
        List<DTS_Application_Checklist_Item__c> checkListItems = [Select id,name,Regulatory_Authorization_Type__c,Regulatory_Authorization_Type__r.name, Related_Application__c from DTS_Application_Checklist_Item__c where Parent_Application__c =: applicationId and Regulatory_Authorization_Type__r.name in: permitNames];
        
        Map<String,DTS_Application_Checklist_Item__c> checklistMap = new Map<String,DTS_Application_Checklist_Item__c>();
        for(DTS_Application_Checklist_Item__c item: checkListItems){
            checklistMap.put(item.Regulatory_Authorization_Type__r.Name,item);
        }
        return checklistMap;
    }

    public static Map<String,List<DTS_RegAuthTypeDependency__c>> getDefaultRelatedApplications(List<String> permitNames){
        List<DTS_RegAuthTypeDependency__c> dependecyList = [select id,DependentRegAuthType__r.Name,ParentRegulatoryAuthType__r.Name,Requirement_Level__c,DTS_AssignedTo_Applicant_Type__c from DTS_RegAuthTypeDependency__c where ParentRegulatoryAuthType__r.Name = :permitNames and DependentRegAuthType__c != null];
        Map<String,List<DTS_RegAuthTypeDependency__c>> dependencyMap = new Map<String,List<DTS_RegAuthTypeDependency__c>>();
        for(DTS_RegAuthTypeDependency__c dependReg : dependecyList){
            List<DTS_RegAuthTypeDependency__c> dependent = new List<DTS_RegAuthTypeDependency__c>();
            if(dependencyMap.get(dependReg.ParentRegulatoryAuthType__r.Name) != null){
                dependent = dependencyMap.get(dependReg.ParentRegulatoryAuthType__r.Name);
            }
            dependent.add(dependReg);
            dependencyMap.put(dependReg.ParentRegulatoryAuthType__r.Name, dependent);
        }
        return dependencyMap;
    }

    public static Map<Id,List<DTS_RegAuthTypeDependency__c>> getDefaultRelatedDocuments(Set<Id> permitids){
        List<DTS_RegAuthTypeDependency__c> dependecyList = [select id,Dependent_Document__c,Requirement_Level__c,ParentRegulatoryAuthType__r.Name,Description__c from DTS_RegAuthTypeDependency__c where ParentRegulatoryAuthType__c = :permitids and Dependent_Document__c != null];
        Map<Id,List<DTS_RegAuthTypeDependency__c>> dependencyMap = new Map<Id,List<DTS_RegAuthTypeDependency__c>>();
        for(DTS_RegAuthTypeDependency__c dependReg : dependecyList){
            List<DTS_RegAuthTypeDependency__c> dependent = new List<DTS_RegAuthTypeDependency__c>();
            if(dependencyMap.get(dependReg.ParentRegulatoryAuthType__c) != null){
                dependent = dependencyMap.get(dependReg.ParentRegulatoryAuthType__c);
            }
            dependent.add(dependReg);
            dependencyMap.put(dependReg.ParentRegulatoryAuthType__c, dependent);
        }
        system.debug('Test#'+ JSON.serialize(dependencyMap));
        return dependencyMap;
    }
}
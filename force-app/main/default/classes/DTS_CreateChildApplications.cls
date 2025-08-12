/**
 * 
 * Copyright (c) 2022, MuniPaaS Corporation, All rights reserved.
 * 
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions 
 * are met:
 * 
 *  - Redistributions of source code must retain the above copyright 
 *    notice, this list of conditions and the following disclaimer.
 *  - Redistributions in binary form must reproduce the above copyright 
 *    notice, this list of conditions and the following disclaimer in 
 *    the documentation and/or other materials provided with the 
 *    distribution.
 *  - Neither the name of MuniPaaS Corporation nor the names of its 
 *    contributors may be used to endorse or promote products derived 
 *    from this software without specific prior written permission.
 * 
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS 
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT 
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR 
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT 
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, 
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT 
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, 
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY 
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT 
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE 
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 * 
 * @description       : 
 * @author            : Manjot Singh
 * @group             : 
 * @last modified on  : 25-03-2025
 * @last modified by  : Manjot Singh
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   12-05-2025   Manjot Singh   Initial Version
**/
global without sharing class DTS_CreateChildApplications implements Callable {
    Map<String,String> businessLicenseTypeMap = new Map<String, String>{
        'isPool' => 'Pool Enclosure',
        'isSeptic' => 'Septic',
        'isGarage' => 'Detached Structure 120',
        'isDeck' => 'House - Deck',
        'isSiteServicing' => 'Site Servicing (ICI)',
        'isDemolish' => 'Demolition',
        'isStandardForm' => 'Building Permit',
        'isSAEP' => 'Site Alteration and Entrance Permit',
        'isPreCon'  => 'Pre-consultation',
        'isWaterAndSanitary' => 'Installation of Water and Sewer Laterals',
        'isSitePlan' => 'Site Plan Control',
        'isZoningByLaw' => 'Zoning By-law Amendment',
        'isOfficalPlan' => 'Official Plan Amendment',
        'isHouseUpto3Units' => 'House Up to 3 Units',
        'isSubdivision' => 'Draft Plan of Subdivision',
        'isCondominium' => 'Draft Plan of Condominium'
        /*'isHouseforLessthen3NewBuild' => 'New Build 105',
        'isAdditionOrAlteration' => 'Addition or Alteration 110',
        
        'isHouseforLessthen3NewUnit' => 'Creating a New unit 106',
        'isHouseforMorethen3NewUnit' => 'New Build 140',
        'isHouseforMorethen3Alteration' => 'Alteration 150',
        'isCommercialNewAddition' => 'Commercial New Addition 505',
        'isCommercialAlteration' => 'Commercial Alteration 515',
        'isAssemblyNewAddition' => 'Assembly project New Addition 405',
        'isAssemblyAlteration' => 'Assembly project New Alteration 415',
        'isIndustrialAlteration' => 'Industrial project New Alteration 615',
        'isIndustrialNewAddition' => 'Industrial project New Unit 605',
        'isInstitutuinalNewAddition' => 'Institutional project New Unit 705',
        'isInstitutionalAlteration' => 'Institutional project Alteration 715',
        'isFarmProject' => 'Farm project 310',
        
        'isNewSign' => 'New Sign 820',
        'isPortableBuilding' => 'Portable Building 825',
        'isTemporaryBuilding' => 'Temporary Building 830',
        'isDesignatedStructure' => 'Designated structure 835'*/
    };

    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        system.debug('input ' + input);
        system.debug('output ' + output);
        system.debug('options ' + options);
        system.debug('action ' + action);

        return invokeMethod(action, input, output, options);
    }
    
    global boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> output, Map<String, Object> options) {

        Boolean result = true;
        
        try {
            if(methodName.equals('createChildApplications')) {
                createChildApplications(input, output);
            } else {
                output.put('result', '');
            }
        } catch (Exception e){
            return false;
        }
        return result;
    }

    private void createChildApplications(Map<String, Object> input, Map<String, Object> output) {
        system.debug('Test#'+JSON.serialize(input));

        String applicationId = input.get('CreateApplication') != null ? (String)((Map<String, Object>)input.get('CreateApplication')).get('ApplicationId') : null;
        if(String.isBlank(applicationId)){
            throw new DTS_CustomException('Application Id is null');
        }
        List<BusinessLicenseApplication> parentApplication = [Select id,PrimaryOwnerId from BusinessLicenseApplication where id =: applicationId];

        List<RegulatoryAuthorizationType> regTypes = [Select id,Name from RegulatoryAuthorizationType];
        Map<String,Id> regTypeMap = new Map<String,Id>();
        for(RegulatoryAuthorizationType reg : regTypes){
            regTypeMap.put(reg.Name, reg.Id);
        }
        List<String> permitBooleansToAdd = new List<String>();

        Set<String> permitBooleans = businessLicenseTypeMap.keySet();
        List<String> regAuthToAdd = new List<String>();
        Map<Id,List<DTS_Application_Checklist_Item__c>> regAuthIdApplicationChecklistMap = new Map<Id,List<DTS_Application_Checklist_Item__c>>();
        
        for(String permit : permitBooleans){
            if(input.get(permit) != null && (Boolean)input.get(permit) == true){
                permitBooleansToAdd.add(permit);
                regAuthToAdd.add(businessLicenseTypeMap.get(permit));
            }
        }
        Map<String,DTS_Application_Checklist_Item__c> existingPermitMap = DTS_Utilities.getExistingPermitMap(regAuthToAdd,applicationId);

        List<DTS_Application_Checklist_Item__c> applicationChecklist = new List<DTS_Application_Checklist_Item__c>(); 
        for(String permitBool: permitBooleansToAdd){
            if(existingPermitMap.get(businessLicenseTypeMap.get(permitBool)) != null){
                continue;
            }
            Id regAuthId = regTypeMap.get(businessLicenseTypeMap.get(permitBool));
            
            DTS_Application_Checklist_Item__c applicationChecklistItem = new DTS_Application_Checklist_Item__c();
            applicationChecklistItem.Regulatory_Authorization_Type__c = regAuthId;
            applicationChecklistItem.parent_application__c = applicationId;
            List<String> childPermits = new List<String>{'isSeptic','isSiteServicing'};
            if(!childPermits.contains(permitBool)){
                applicationChecklistItem.DTS_Is_ParentApplication__c = true;
            }

            applicationChecklist.add(applicationChecklistItem);

            List<DTS_Application_Checklist_Item__c> applicationChecklistListForMap = regAuthIdApplicationChecklistMap.get(regAuthId);
            If(applicationChecklistListForMap != null){
                applicationChecklistListForMap.add(applicationChecklistItem);
            } else {
                applicationChecklistListForMap = new List<DTS_Application_Checklist_Item__c>{applicationChecklistItem};
            }  
            regAuthIdApplicationChecklistMap.put(regAuthId, applicationChecklistListForMap);
        }

        Map<String,List<DTS_RegAuthTypeDependency__c>> applicationDependencyMap = DTS_Utilities.getDefaultRelatedApplications(regAuthToAdd);

        for(List<DTS_RegAuthTypeDependency__c> dependencyList : applicationDependencyMap.values()){
            for(DTS_RegAuthTypeDependency__c dependency : dependencyList){
                if(String.isNotBlank(dependency.DTS_AssignedTo_Applicant_Type__c)){
                    continue;
                }
                DTS_Application_Checklist_Item__c applicationChecklistItem = new DTS_Application_Checklist_Item__c();
                applicationChecklistItem.Regulatory_Authorization_Type__c = dependency.DependentRegAuthType__c;
                applicationChecklistItem.parent_application__c = applicationId;
                applicationChecklistItem.Requirement_Level__c = dependency.Requirement_Level__c;
                applicationChecklist.add(applicationChecklistItem);

                List<DTS_Application_Checklist_Item__c> applicationChecklistListForMap = regAuthIdApplicationChecklistMap.get(dependency.DependentRegAuthType__c);
                If(applicationChecklistListForMap != null){
                    applicationChecklistListForMap.add(applicationChecklistItem);
                } else {
                    applicationChecklistListForMap = new List<DTS_Application_Checklist_Item__c>{applicationChecklistItem};
                }  
                regAuthIdApplicationChecklistMap.put(dependency.DependentRegAuthType__c, applicationChecklistListForMap);

            }
        }
        
        insert applicationChecklist;

        System.debug('Test#'+Json.serialize(regAuthIdApplicationChecklistMap));

        List<DocumentChecklistItem> documentCheckList = new List<DocumentChecklistItem>();
        Map<Id,List<DTS_RegAuthTypeDependency__c>> documentDependencyMap = DTS_Utilities.getDefaultRelatedDocuments(regAuthIdApplicationChecklistMap.keySet());
        if(documentDependencyMap == null || documentDependencyMap.isEmpty()){
            return;
        }
        
        for(Id regAuthId : regAuthIdApplicationChecklistMap.keySet()){
            System.debug('Test#'+regAuthId);
            if(documentDependencyMap.get(regAuthId) == null){
                continue;
            }
            for(DTS_RegAuthTypeDependency__c dependency : documentDependencyMap.get(regAuthId)){
                System.debug('Test#'+regAuthId);
                for(DTS_Application_Checklist_Item__c insertedApplicationChecklist : regAuthIdApplicationChecklistMap.get(regAuthId)){
                    //for(DTS_RegAuthTypeDependency__c dependency : dependencyList){
                        DocumentChecklistItem documentCheckListItem = new DocumentChecklistItem();
                        documentCheckListItem.Name = dependency.Dependent_Document__c;
                        documentCheckListItem.parentRecordId = applicationId;
                        documentCheckListItem.instruction = dependency.Description__c;
                        documentCheckListItem.Requirement_Level__c = dependency.Requirement_Level__c;
                        documentCheckListItem.DTS_Application_Check_File_Pertains_To__c = insertedApplicationChecklist.id;

                        documentCheckList.add(documentCheckListItem);
                    //}
                }
                
            }
        }

        insert documentCheckList;
    }

    public BusinessLicenseApplication createNewChildApplication(BusinessLicenseApplication parentApplication,Id licenseTypeId){
        BusinessLicenseApplication childApplication = new BusinessLicenseApplication();
        childApplication.status = 'New';
        childApplication.PrimaryOwnerId = parentApplication.PrimaryOwnerId;
        childApplication.LicenseTypeId = licenseTypeId;
        childApplication.AppliedDate = System.now();
        childApplication.Category = 'Permit';
        return childApplication;
    }
}
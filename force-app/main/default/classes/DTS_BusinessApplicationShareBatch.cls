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
 * 1.0   25-03-2025   Manjot Singh   Initial Version
**/
public without sharing class DTS_BusinessApplicationShareBatch implements Database.Batchable<SObject> {
    
    List<Id> Ids; 
    String idType;

    public DTS_BusinessApplicationShareBatch() {}

    public DTS_BusinessApplicationShareBatch(List<Id> Ids, String idType) {
        this.Ids = Ids;
        this.idType = idType;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        
        if(idType == 'ApplicationIds'){
            return  Database.getQueryLocator([SELECT id,LicenseTypeId FROM BusinessLicenseApplication WHERE Id IN :Ids]);
        } else {
            List<Id> applicationIds = new List<Id>();
            for(PublicApplicationParticipant par: [SELECT Id, ParticipantId,ApplicationId FROM PublicApplicationParticipant WHERE ParticipantId IN :Ids]){
                applicationIds.add(par.ApplicationId);
            }
            return  Database.getQueryLocator([SELECT id,LicenseTypeId FROM BusinessLicenseApplication WHERE Id IN :applicationIds]);
        }
    }

    public void execute(Database.BatchableContext BC, List<BusinessLicenseApplication> applications) {
        List<RegulatoryAuthorizationType> regAuths = [Select id from RegulatoryAuthorizationType where name = 'Project'];
        Id projectId = regAuths[0].Id;

        List<Id> conIds = new List<Id>();
        Map<Id,Set<Id>> contactApplicationId = new Map<Id,Set<Id>>();
        List<BusinessLicenseApplicationShare> shares = new List<BusinessLicenseApplicationShare>();
        
        Set<Id> projectApplicationId = new Set<Id>();
        List<Id> childApplicationIds = new List<Id>();

        for(BusinessLicenseApplication app : applications){
            if(app.LicenseTypeId == projectId){
                projectApplicationId.add(app.Id);
            } else {
                childApplicationIds.add(app.Id);
            }
        }

        List<DTS_Application_Checklist_Item__c> checkListItems = [select id,Parent_Application__c from DTS_Application_Checklist_Item__c where Related_Application__c = : childApplicationIds and Parent_Application__r.LicenseTypeId =: projectId];
        for(DTS_Application_Checklist_Item__c item: checkListItems){
            projectApplicationId.add(item.Parent_Application__c);
        }
        
        List<DTS_Application_Checklist_Item__c> allChildApplicationList = [select id,Related_Application__c,DTS_Is_ParentApplication__c,Parent_Application__c from DTS_Application_Checklist_Item__c where Parent_Application__c =: projectApplicationId];
        Map<Id,List<Id>> projectChildApplications = new Map<Id,List<Id>>();
        Map<Id,Id> projectParentApplications = new Map<Id,Id>();
        Set<Id> allChildApplications = new Set<Id>();
        for(DTS_Application_Checklist_Item__c item: allChildApplicationList){
            List<Id> childApps = projectChildApplications.get(item.Parent_Application__c);
            if(childApps == null){
                childApps = new List<Id>();
            }
            if(String.isNotBlank(item.Related_Application__c)){
                childApps.add(item.Related_Application__c);
                allChildApplications.add(item.Related_Application__c);
            }
            projectChildApplications.put(item.Parent_Application__c,childApps);
            if(item.DTS_Is_ParentApplication__c){
                projectParentApplications.put(item.Parent_Application__c,item.Related_Application__c);
            }
        }

        system.debug('Test#'+projectChildApplications);
        system.debug('Test#'+projectParentApplications);
        system.debug('Test#'+allChildApplications);
        Map<Id,BusinessLicenseApplication> allApplicationsWithParticipants = new Map<Id,BusinessLicenseApplication>([select id,(select id,ParticipantId,ApplicationId from Applications) from BusinessLicenseApplication where id in: allChildApplications]);
        Map<Id,BusinessLicenseApplication> parentApplicationsWithParticipants = new Map<Id,BusinessLicenseApplication>([select id,(select id,ParticipantId,ApplicationId from Applications) from BusinessLicenseApplication where id in: projectParentApplications.values()]);
        
        Set<Id> listOfAllApplications = new Set<Id>();
        listOfAllApplications.addAll(allChildApplications);
        listOfAllApplications.addAll(projectChildApplications.keySet());
        system.debug('listOfAllApplications#'+listOfAllApplications);

        List<BusinessLicenseApplicationShare> existingShares = [select id,ParentId,UserOrGroupId from BusinessLicenseApplicationShare where ParentId in: listOfAllApplications];
        Map<String,BusinessLicenseApplicationShare> shareMap = new Map<String,BusinessLicenseApplicationShare>();
        for(BusinessLicenseApplicationShare share: existingShares){
            shareMap.put(share.ParentId+'_'+share.UserOrGroupId,share);
        }

        system.debug('shareMap#'+shareMap);

        Map<Id,List<Id>> applicationOwnerIdMap = new Map<Id,List<Id>>();
        Map<Id,Id> applicationContactIdMap = new Map<Id,Id>();
        for(BusinessLicenseApplication app: [select id,ownerId from BusinessLicenseApplication where id in: listOfAllApplications]){
            if(!applicationOwnerIdMap.containsKey(app.ownerId)){
                applicationOwnerIdMap.put(app.ownerId,new List<Id>{app.Id});
            } else {
                applicationOwnerIdMap.get(app.ownerId).add(app.Id);
            }
        }

        for(User us: [select id,ContactId from User where id in: applicationOwnerIdMap.keySet()]){
            List<Id> appId = applicationOwnerIdMap.get(us.Id);
            if(appId == null) continue;
            for(Id appIds : appId){
                applicationContactIdMap.put(appIds,us.ContactId);
            }
        }

        List<BusinessLicenseApplicationShare> appShares = new List<BusinessLicenseApplicationShare>();
        for(Id preId : projectChildApplications.keySet()){
            system.debug('preId#'+preId);
            Id parentApplicationId = projectParentApplications.get(preId);
            BusinessLicenseApplication parApplication = parentApplicationsWithParticipants.get(parentApplicationId);
            if(parApplication != null){
                system.debug('parApplication#'+parApplication);
                for(PublicApplicationParticipant par : parApplication.Applications){
                    if(par.participantId == applicationContactIdMap.get(preId) ){
                        continue;
                    }
                    system.debug('par#'+par);
                    conIds.add(par.ParticipantId);
                    Set<Id> ids = contactApplicationId.get(par.ParticipantId);
                    if(ids == null){
                        ids = new Set<Id>();
                    }
                    ids.add(preId);
                    contactApplicationId.put(par.ParticipantId,ids);
                }
            }
            
            for(Id childApp : projectChildApplications.get(preId)){
                BusinessLicenseApplication childApplication = allApplicationsWithParticipants.get(childApp);
                List<PublicApplicationParticipant> applicationParticipants = new List<PublicApplicationParticipant>();
                if(childApplication == null){
                    continue;
                }
                if(childApplication.Applications != null && childApplication.Applications.size() > 0){
                    applicationParticipants.addAll(childApplication.Applications);
                }
                if(parApplication.Applications != null && parApplication.Applications.size() > 0){
                    applicationParticipants.addAll(parApplication.Applications);
                }
                
                for(PublicApplicationParticipant par : applicationParticipants){
                    if(par.participantId == applicationContactIdMap.get(childApp) ){
                        continue;
                    }
                    conIds.add(par.ParticipantId);
                    Set<Id> ids = contactApplicationId.get(par.ParticipantId);
                    if(ids == null){
                        ids = new Set<Id>();
                    }
                    ids.add(childApp);
                    contactApplicationId.put(par.ParticipantId,ids);
                }
            }
        }

        system.debug('Test#'+contactApplicationId);
        for(User u: [SELECT Id,contactId,contact.AccountId FROM User WHERE ContactId IN :conIds and IsActive = true]){
            Set<Id> applicationIds = contactApplicationId.get(u.contactId);
            for(Id appid :  applicationIds){
                if(shareMap.get(appId+'_'+u.Id) != null){
                    continue;
                }
                BusinessLicenseApplicationShare blas = new BusinessLicenseApplicationShare ();
                blas.ParentId = appid;
                blas.UserOrGroupId  = u.Id;
                blas.RowCause = 'Manual';
                blas.AccessLevel = 'Edit';
                shares.add(blas);
            }
        }
        insert shares;
    }

    public void finish(Database.BatchableContext BC) {
    }


}
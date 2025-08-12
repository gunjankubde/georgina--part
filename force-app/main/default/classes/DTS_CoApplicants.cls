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
global without sharing class DTS_CoApplicants implements Callable {
    Id individualRecordId = MP_SiteLoginUtilities.getRecordTypeId('Account', 'Individual');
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
            if(methodName.equals('createUsers')) {
                createUsers(input, output);
            } else if(methodName.equals('createUserAndSchedule1Invite')) {
                createUsers(input, output);
            } else if(methodName.equals('createAssignedDependentApplication')) {
                createAssignedDependentApplication(input, output);
            } else {
                output.put('result', '');
            }
        } catch (Exception e){
            return false;
        }
        return result;
    }

    private void createUsers(Map<String, Object> input, Map<String, Object> output) {
        try {
            system.debug('Test#'+input);
            List<PublicApplicationParticipant> participants = new List<PublicApplicationParticipant>();
            DTS_CoApplicantParser.DesrializedCoApplicantData dt = DTS_CoApplicantParser.parse(JSON.serialize(input.get('CoApplicantData')));
            system.debug(dt);
            
            Map<String,DTS_CoApplicantParser.CoApplicant> emailJSONObjectMap = new Map<String,DTS_CoApplicantParser.CoApplicant>();
            List<String> emailList = new List<String>();
            Set<String> emailNotInContact = new Set<String>();
            Set<String> emailNotInUser = new Set<String>();

            for(DTS_CoApplicantParser.CoApplicant coApplicant: dt.CoApplicantList) {
                emailList.add(coApplicant.CoApplicantEmail);
                emailJSONObjectMap.put(coApplicant.CoApplicantEmail, coApplicant);
            }

            emailNotInContact = new Set<String>(emailList);
            emailNotInUser = new Set<String>(emailList);

            Map<String,User> emailUserMap = new Map<String,User>();
            for(User us : [select id,contact.email,contact.accountId from user where contact.email =: emailList]){
                emailUserMap.put(us.contact.email, us);
                emailNotInUser.remove(us.contact.email);
                emailNotInContact.remove(us.contact.email);
            }

            Map<String,Contact> emailContactMap = new Map<String,Contact>();
            for(Contact con : [select id,email,accountId from contact where email =: emailList and accountId != null and account.recordTypeId != :individualRecordId]){
                emailContactMap.put(con.email, con);
                emailNotInContact.remove(con.email);
            }
            Map<String,Account> accMap;
            if(emailNotInUser.size() > 0 || emailNotInContact.size() > 0) {
                system.debug('test#'+dt.ApplicationId);
                accMap = createContactAndSendInvite(emailNotInContact, emailJSONObjectMap, dt.ApplicationId);
            }
            Id contactId;
            List<RegulatoryAuthorizationType> reg = [Select Do_not_send_Applicant_Invite__c from RegulatoryAuthorizationType where id in (Select licenseTypeId from BusinessLicenseApplication where id =: dt.ApplicationId)];
            for(DTS_CoApplicantParser.CoApplicant coApplicant: dt.CoApplicantList) {
                //Id participantId = emailUserMap.get(coApplicant.CoApplicantEmail) == null ? null : emailUserMap.get(coApplicant.CoApplicantEmail).contact.AccountId;
                contactId = emailUserMap.get(coApplicant.CoApplicantEmail) == null ? null : emailUserMap.get(coApplicant.CoApplicantEmail).contactId;
                if(contactId == null) {
                    //participantId = emailContactMap.get(coApplicant.CoApplicantEmail) == null ? null : emailContactMap.get(coApplicant.CoApplicantEmail).AccountId;
                    contactId = emailContactMap.get(coApplicant.CoApplicantEmail) == null ? null : emailContactMap.get(coApplicant.CoApplicantEmail).Id;
                }
                if(contactId == null) {
                    //participantId = accMap.get(coApplicant.CoApplicantEmail).Id;
                    contactId =  accMap.get(coApplicant.CoApplicantEmail.toLowerCase()) != null ? accMap.get(coApplicant.CoApplicantEmail.toLowerCase()).PersoncontactId : null;
                }
                String coApplicantType = coApplicant.CoApplicantTypeBlock != null ? coApplicant.CoApplicantTypeBlock[0] : null;
                Boolean sendInvite = true;
                if(reg.size() > 0 && String.isnotBlank(reg[0].Do_not_send_Applicant_Invite__c) && String.isNotBlank(coApplicantType)){
                    sendInvite = !reg[0].Do_not_send_Applicant_Invite__c.contains(coApplicantType);
                }
                participants.add(new PublicApplicationParticipant(
                    ParticipantId = contactId,
                    ApplicationId = dt.ApplicationId,
                    Role = coApplicantType,
                    DTS_Send_Default_Email_Invite__c = sendInvite
                ));
            }
            system.debug('test#'+participants);
            insert participants;
            
        }
        catch (Exception ex) {
            System.debug('Error in createUsers: ' + ex.getMessage());            
        }
    }

    private Map<String,Account> createContactAndSendInvite(Set<String> emailNotInContact,Map<String,DTS_CoApplicantParser.CoApplicant> emailJSONObjectMap, Id ApplicantId){
        
        Map<String,Account> accountMap = new Map<String,Account>();
        List<Account> personAcountList = new List<Account>();
        for(String email : emailNotInContact){
			
            DTS_CoApplicantParser.CoApplicant coApplicant = emailJSONObjectMap.get(email);
            system.debug('Test#'+coApplicant.CoApplicantAddress);
            Account acc = new Account(FirstName = coApplicant.CoApplicantFirstName,
                LastName = coApplicant.CoApplicantLastName,
                PersonEmail = coApplicant.CoApplicantEmail,
                Phone = coApplicant.CoApplicantPhone,
                ownerId = [select id from user where name = 'MuniPaaS Admin'][0].id,
                RecordTypeId = individualRecordId
            );

            if(coApplicant.CoApplicantAddress != null){
                acc.BillingStreet = (String.isNotBlank(coApplicant.CoApplicantAddress.CoApplicantUnitNumber) ? coApplicant.CoApplicantAddress.CoApplicantUnitNumber : '')+' '+(String.isNotBlank(coApplicant.CoApplicantAddress.CoApplicantStreetNumber) ? coApplicant.CoApplicantAddress.CoApplicantStreetNumber : '') + ' '+ (String.isNotBlank(coApplicant.CoApplicantAddress.CoApplicantStreetName) ?  coApplicant.CoApplicantAddress.CoApplicantStreetName : '') ;
                acc.BillingCity = coApplicant.CoApplicantAddress.CoApplicantMunicipality;
                acc.BillingState = coApplicant.CoApplicantAddress.CoApplicantProvince;
                acc.BillingPostalCode = coApplicant.CoApplicantAddress.CoApplicantPostalCode;
            }
            personAcountList.add(acc);

        }

        insert personAcountList;

        List<Account> accs = [Select id,PersonEmail,personcontactId from account where id =: personAcountList];

        createAccountShare(accs);

        for(Account acc : accs){
            accountMap.put(acc.PersonEmail,acc);
        }
        
        return accountMap;

    }

    private void createAssignedDependentApplication(Map<String, Object> input, Map<String, Object> output) {
        try {
            List<DTS_Application_Checklist_Item__c> checkListitems = new List<DTS_Application_Checklist_Item__c>();
            //List<DTS_Send_Communication__e> sendCommunicationEvent = new List<DTS_Send_Communication__e>();
            system.debug('Test#'+input);
            String applicationId = (String)input.get('ApplicationId');
            String projectId = applicationId;
            
            List<BusinessLicenseApplication> application = [select id,licenseTypeId from BusinessLicenseApplication where id =: applicationId];
            List<DTS_Application_Checklist_Item__c> projectApplication = [select id,Parent_Application__c from DTS_Application_Checklist_Item__c where Related_Application__c =: applicationId and Parent_Application__r.LicenseType.Name = 'Project'];
            
            if(projectApplication.size() > 0){
                projectId = projectApplication[0].Parent_Application__c;
            }

            if(application.size() == 0){
                return;
            }
            List<DTS_RegAuthTypeDependency__c> dependency =  [select id,DTS_AssignedTo_Applicant_Type__c,DependentRegAuthType__c from DTS_RegAuthTypeDependency__c where ParentRegulatoryAuthType__c =: application[0].licenseTypeId and DTS_AssignedTo_Applicant_Type__c != null and DependentRegAuthType__c != null];
            if(dependency.size() == 0){
                return;
            }
            List<PublicApplicationParticipant> participants = [Select id,Role,ParticipantId from PublicApplicationParticipant where ApplicationId =: applicationId];
            
            Map<String,List<PublicApplicationParticipant>> participantMap = new Map<String,List<PublicApplicationParticipant>>();
            for(PublicApplicationParticipant participant : participants) {

                if(participantMap.containsKey(participant.Role)){
                    List<PublicApplicationParticipant> childParticipants = participantMap.get(participant.Role);
                    childParticipants.add(participant);
                    participantMap.put(participant.Role,childParticipants);
                } else {
                    participantMap.put(participant.Role,new List<PublicApplicationParticipant>{participant});
                }
            }

            for(DTS_RegAuthTypeDependency__c dep: dependency){

                if(participantMap.containsKey(dep.DTS_AssignedTo_Applicant_Type__c)){
                    List<PublicApplicationParticipant> participantList = participantMap.get(dep.DTS_AssignedTo_Applicant_Type__c);
                    for(PublicApplicationParticipant participant : participantList) {

                        if(participant.ParticipantId != null){
                            DTS_Application_Checklist_Item__c item = new DTS_Application_Checklist_Item__c();
                            item.Parent_Application__c = projectId;
                            item.Assigned_Participant__c = participant.Id;
                            item.Regulatory_Authorization_Type__c = dep.DependentRegAuthType__c;
                            checkListitems.add(item);

                            /*DTS_Send_Communication__e event = new DTS_Send_Communication__e();
                            event.Record_Id__c = applicationId;
                            event.Contact_Id__c = participant.ParticipantId;
                            event.Template_Name__c = 'DependentApplicationInvite';

                            sendCommunicationEvent.add(event);*/
                        }
                    }
                }
            }
            if(checkListitems.size() > 0){
                insert checkListitems;
            }
            /*if(sendCommunicationEvent.size() > 0){
                EventBus.publish(sendCommunicationEvent);
            }*/
        } catch(exception e){

        }
    }

    private void createAccountShare(List<Account> personAcountList){
        List<AccountShare> shares = new List<AccountShare>();
        for(Account acc : personAcountList){
            
            shares.add(new AccountShare(
                AccountId = acc.Id,
                UserOrGroupId = UserInfo.getUserId(),
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'Read',
                RowCause = 'Manual'
            ));
        }
        
        insert shares;
    }

    @InvocableMethod(Label = 'Create Share records')
    public static void createShareRecords(List<Id> applicationIds){
        try {
            Database.executeBatch(new DTS_BusinessApplicationShareBatch(applicationIds, 'ApplicationIds'));
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}
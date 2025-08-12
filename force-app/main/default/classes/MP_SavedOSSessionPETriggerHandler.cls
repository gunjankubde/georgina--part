/**
 * 
 * Copyright (c) 2024, MuniPaaS Corporation, All rights reserved.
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
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-16-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   04-8-2025   MuniPaaS Corporation               Initial Version
**/
public class MP_SavedOSSessionPETriggerHandler extends MP_Common_TriggerHandler {
    private Map<Id, MP_Saved_OS_Session_PE__e>                    newSObject;
    private Map<Id, MP_Saved_OS_Session_PE__e>                    oldSObject;
    private List<MP_Saved_OS_Session_PE__e>                       newListSObject;
    private List<MP_Saved_OS_Session_PE__e>                       oldListSObject;
    private String                              thisObject = 'MP_Saved_OS_Session_PE__e';

    public MP_SavedOSSessionPETriggerHandler() {
        this.newSObject                 = (Map<Id, MP_Saved_OS_Session_PE__e>)    Trigger.newMap;
        this.oldSObject                 = (Map<Id, MP_Saved_OS_Session_PE__e>)    Trigger.oldMap;
        this.newListSObject             = (List<MP_Saved_OS_Session_PE__e>)       Trigger.new;
        this.oldListSObject             = (List<MP_Saved_OS_Session_PE__e>)       Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void afterInsert() {
        if (this.passControl(thisObject, 'createApplicationDraft')) createApplicationDraft();
    }

    /***************************************
     * Private Functions
     ***************************************/

     public void createApplicationDraft() {
        system.debug('Test#'+JSON.serialize(this.newSObject));
        system.debug('Test#'+JSON.serialize(this.oldSObject));
        List<Id> savedSessionIds = new List<Id>();
        for(MP_Saved_OS_Session_PE__e platEvent : newListSObject){
             savedSessionIds.add(platEvent.OmniScriptSavedSessionId__c);
        }
        System.debug('MP_SavedOSSessionPETriggerHandler.createApplicationDraft: Entered');
        List<BusinessLicenseApplication> applicationsToUpdate = new List<BusinessLicenseApplication>();

        List<OmniScriptSavedSession> savedSessionsMap = new  List<OmniScriptSavedSession>([SELECT Id
                                                        ,Name
                                                        ,resumeUrl
                                                        ,RelatedRecordIdentifier 
                                                    FROM OmniScriptSavedSession 
                                                    WHERE Id IN: savedSessionIds]);
        for(OmniScriptSavedSession savedSessionObj : savedSessionsMap){
            if(String.isNotBlank(savedSessionObj.RelatedRecordIdentifier) && savedSessionObj.RelatedRecordIdentifier.startsWith(BusinessLicenseApplication.SObjectType.getDescribe().getKeyPrefix())){
                BusinessLicenseApplication application = new BusinessLicenseApplication();
                application.Id = savedSessionObj.RelatedRecordIdentifier;
                application.MP_Resume_Application_Link__c = savedSessionObj.resumeUrl;
                applicationsToUpdate.add(application);
            }
        }
        if(applicationsToUpdate.size() > 0){
            update applicationsToUpdate;
        }
     }
    
}
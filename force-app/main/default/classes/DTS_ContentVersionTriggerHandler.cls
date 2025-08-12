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
 * 1.0   17-07-2025   Manjot Singh   Initial Version
**/

public with sharing class DTS_ContentVersionTriggerHandler extends MP_Common_TriggerHandler {
    private Map<Id, ContentVersion>                    newSObject;
    private Map<Id, ContentVersion>                    oldSObject;
    private List<ContentVersion>                       newListSObject;
    private List<ContentVersion>                       oldListSObject;
    private String  thisObject = 'ContentVersion';

    public DTS_ContentVersionTriggerHandler() {
        this.newSObject                 = (Map<Id, ContentVersion>)    Trigger.newMap;
        this.oldSObject                 = (Map<Id, ContentVersion>)    Trigger.oldMap;
        this.newListSObject             = (List<ContentVersion>)       Trigger.new;
        this.oldListSObject             = (List<ContentVersion>)       Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void afterInsert() {
        if (this.passControl(thisObject, 'changeStatusOfDocumentChecklIstItem')) changeStatusOfDocumentChecklIstItem();
    }

    /***************************************
     * Private Functions
     ***************************************/

     public void changeStatusOfDocumentChecklIstItem() {
        system.debug('Test#'+JSON.serialize(this.newSObject));
        String documentChecklistPrefix = DocumentChecklistItem.SObjectType.getDescribe().getKeyPrefix();
        
        List<Id> contentDocumentIds = new List<Id>();
        List<Id> documentCheckListIds = new List<Id>();
        for(ContentVersion cv : newListSObject){
            contentDocumentIds.add(cv.ContentDocumentId);
        }
        for(ContentDocumentLink cdl : [select id,LinkedEntityId from ContentDocumentLink where ContentDocumentId IN :contentDocumentIds]){
            if(((String)cdl.LinkedEntityId).startsWith(documentChecklistPrefix)){
                documentCheckListIds.add(cdl.LinkedEntityId);
            }
        }
        
        List<DocumentChecklistItem> dclItemsToUpdate = [SELECT Id, Status FROM DocumentChecklistItem WHERE Id IN :documentCheckListIds];
        for(DocumentChecklistItem dcl : dclItemsToUpdate){
            dcl.Status = 'New';
        }
        update dclItemsToUpdate;
     }
}
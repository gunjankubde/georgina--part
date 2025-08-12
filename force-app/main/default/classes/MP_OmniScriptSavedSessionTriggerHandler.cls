/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Thu Apr 03 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Thu Apr 03 2025           Deep Desai                   Initial Version
 ***/

public with sharing class MP_OmniScriptSavedSessionTriggerHandler extends MP_Common_TriggerHandler{

    private Map<Id, OmniScriptSavedSession>                    newSObject;
    private Map<Id, OmniScriptSavedSession>                    oldSObject;
    private List<OmniScriptSavedSession>                       newListSObject;
    private List<OmniScriptSavedSession>                       oldListSObject;
    private String                              thisObject = 'OmniScriptSavedSession';

    public MP_OmniScriptSavedSessionTriggerHandler() {
        this.newSObject                 = (Map<Id, OmniScriptSavedSession>)    Trigger.newMap;
        this.oldSObject                 = (Map<Id, OmniScriptSavedSession>)    Trigger.oldMap;
        this.newListSObject             = (List<OmniScriptSavedSession>)       Trigger.new;
        this.oldListSObject             = (List<OmniScriptSavedSession>)       Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void afterInsert() {
        if (this.passControl(thisObject, 'publishPE')) publishPE();
    }

    public override void afterUpdate() {
        if (this.passControl(thisObject, 'publishPE')) publishPE();
    }

    /***************************************
     * Private Functions
     ***************************************/

     public void publishPE() {
        System.debug('MP_OmniScriptSavedSessionTriggerHandler.publishPE()');
        List<MP_Saved_OS_Session_PE__e> savedSessionEvents = new List<MP_Saved_OS_Session_PE__e>();
        for(OmniScriptSavedSession savedSession :  this.newListSObject){
            MP_Saved_OS_Session_PE__e savedSessionEvent = new MP_Saved_OS_Session_PE__e(OmniScriptSavedSessionId__c = savedSession.Id);
            savedSessionEvents.add(savedSessionEvent);
        }
        
        if(!savedSessionEvents.isEmpty() && !Test.isRunningTest())  EventBus.publish(savedSessionEvents);

    }
}
/**
 * @description       : 
 * @author            : Manjot Singh (ms@munipaas.com)
 * @group             : 
 * @last modified on  : 01-05-2022
 * @last modified by  : Manjot Singh (ms@munipaas.com)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   01-05-2022   Manjot Singh (ms@munipaas.com)   Initial Version
**/
public with sharing class DTS_UserTriggerHandler extends MP_Common_TriggerHandler {
    private Map<Id, User>                    newSObject;
    private Map<Id, User>                    oldSObject;
    private List<User>                       newListSObject;
    private List<User>                       oldListSObject;
    private String                           thisObject = 'User';

    public DTS_UserTriggerHandler() {
        this.newSObject                 = (Map<Id, User>)    Trigger.newMap;
        this.oldSObject                 = (Map<Id, User>)    Trigger.oldMap;
        this.newListSObject             = (List<User>)       Trigger.new;
        this.oldListSObject             = (List<User>)       Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void afterInsert() {
        if (this.passControl(thisObject, 'createShareRecords')) createShareRecords();
    }

    /***************************************
     * Private Functions
     ***************************************/

     public void createShareRecords() {
        system.debug('Test#'+JSON.serialize(this.newSObject));
        system.debug('Test#'+JSON.serialize(this.oldSObject));
        List<Id> contactIds = new List<Id>();
        for(User u : newListSObject){
            if(String.isNotBlank(u.contactId)){
                contactIds.add(u.contactId);
            }
        }
        system.debug('test#'+contactIds);

        if(contactIds.size() > 0){
            Database.executeBatch(new DTS_BusinessApplicationShareBatch(contactIds,'ContactIds'));
        }
        
     }
}
/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 01-21-2025
 * @last modified by  : MuniPaaS Corporation (AKM) 
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   01-21-2025   MuniPaaS Corporation (AKM)   Initial Version
**/

public virtual class MP_Common_TriggerHandler {
    
    // static map of handlername, times run() was invoked
    private static Map<String, LoopCount> loopCountMap;
    private static Set<String> bypassedHandlers;
    private List<SObject> newSObject;
    private List<SObject> oldSObject;
    private List<MP_Trigger_Control__mdt> triggerSentries;

    // the current context of the trigger, overridable in tests
    @TestVisible
    private TriggerContext context;

    // the current context of the trigger, overridable in tests
    @TestVisible
    private Boolean isTriggerExecuting;

    // static initialization
    static {
        loopCountMap = new Map<String, LoopCount>();
        bypassedHandlers = new Set<String>();
    }
    
    // constructor
    public MP_Common_TriggerHandler() {
        this.setTriggerContext();
        this.newSObject = (List<SObject>) Trigger.new;
        this.oldSObject = (List<SObject>) Trigger.old;
        this.setupTriggerSentries();
        System.Debug ('MP_Common_TriggerHandler: Initialized : trigger ' 
                        + getHandlerName() + ' in context ' + this.context);
    }

    /***************************************
     * public instance methods
     ***************************************/

    // main method that will be called during execution
    public void run() {
        if(!validateRun()) return;
        addToLoopCount();
        System.debug('MP_Common_TriggerHandler: Executing : trigger ' 
                        + getHandlerName() + ' in context ' + this.context );
        // dispatch to the correct handler method
        try {
            if(this.context == TriggerContext.BEFORE_INSERT) {
                this.beforeInsert();
            } else if(this.context == TriggerContext.BEFORE_UPDATE) {
                this.beforeUpdate();
            } else if(this.context == TriggerContext.BEFORE_DELETE) {
                this.beforeDelete();
            } else if(this.context == TriggerContext.AFTER_INSERT) {
                this.afterInsert();
            } else if(this.context == TriggerContext.AFTER_UPDATE) {
                this.afterUpdate();
            } else if(this.context == TriggerContext.AFTER_DELETE) {
                this.afterDelete();
            } else if(this.context == TriggerContext.AFTER_UNDELETE) {
                this.afterUndelete();
            }
        }
        catch (DMLException e) {
            for (Integer i = 0; i < e.getNumDml(); i++) {
                for (sObject a : newSObject){
                    a.addError(e.getMessage() + ' while processing trigger ' + getHandlerName() 
                                + ' in context ' + this.context + ' on line ' + e.getLineNumber());
                    System.debug('MP_Common_TriggerHandler: The following DMLexception has occurred: ' 
                                + e.getMessage() + ' while processing trigger ' + getHandlerName() 
                                + ' in context ' + this.context + ' on line ' + e.getLineNumber());
                }
            }
        }

    }

    public Boolean passControl (String sob, String function) {
        Boolean ret = true;
        for (MP_Trigger_Control__mdt  ts: triggerSentries) {
            // If a custom Setting exists where Disabled__c = TRUE then return false.
            if (ts.SObject__c == sob && ts.Function_Name__c == function ) ret = false;
        }
        return ret;
    }      
    
    public void setMaxLoopCount(Integer max) {
        String handlerName = getHandlerName();
        if(!MP_Common_TriggerHandler.loopCountMap.containsKey(handlerName)) {
            MP_Common_TriggerHandler.loopCountMap.put(handlerName, new LoopCount(max + 1));
        } else {
            MP_Common_TriggerHandler.loopCountMap.get(handlerName).setMax(max + 1);
        }
    }

    public void clearMaxLoopCount() {
        this.setMaxLoopCount(-1);
    }

    /***************************************
     * public static methods
     ***************************************/

    public static void bypass(String handlerName) {
        MP_Common_TriggerHandler.bypassedHandlers.add(handlerName);
    }

    public static void clearBypass(String handlerName) {
        MP_Common_TriggerHandler.bypassedHandlers.remove(handlerName);
    }

    public static Boolean isBypassed(String handlerName) {
        return MP_Common_TriggerHandler.bypassedHandlers.contains(handlerName);
    }

    public static void clearAllBypasses() {
        MP_Common_TriggerHandler.bypassedHandlers.clear();
    }

    /***************************************
     * private instancemethods
     ***************************************/

    @TestVisible
    private void setTriggerContext() {
        this.setTriggerContext(null, false);
    }

    @TestVisible
    private void setTriggerContext(String ctx, Boolean testMode) {
        if(!Trigger.isExecuting && !testMode) {
            this.isTriggerExecuting = false;
            return;
        } else {
            this.isTriggerExecuting = true;
        }
        
        if((Trigger.isExecuting && Trigger.isBefore && Trigger.isInsert) ||
                (ctx != null && ctx == 'before insert')) {
            this.context = TriggerContext.BEFORE_INSERT;
        } else if((Trigger.isExecuting && Trigger.isBefore && Trigger.isUpdate) ||
                (ctx != null && ctx == 'before update')){
            this.context = TriggerContext.BEFORE_UPDATE;
        } else if((Trigger.isExecuting && Trigger.isBefore && Trigger.isDelete) ||
                (ctx != null && ctx == 'before delete')) {
            this.context = TriggerContext.BEFORE_DELETE;
        } else if((Trigger.isExecuting && Trigger.isAfter && Trigger.isInsert) ||
                (ctx != null && ctx == 'after insert')) {
            this.context = TriggerContext.AFTER_INSERT;
        } else if((Trigger.isExecuting && Trigger.isAfter && Trigger.isUpdate) ||
                (ctx != null && ctx == 'after update')) {
            this.context = TriggerContext.AFTER_UPDATE;
        } else if((Trigger.isExecuting && Trigger.isAfter && Trigger.isDelete) ||
                (ctx != null && ctx == 'after delete')) {
            this.context = TriggerContext.AFTER_DELETE;
        } else if((Trigger.isExecuting && Trigger.isAfter && Trigger.isUndelete) ||
                (ctx != null && ctx == 'after undelete')) {
            this.context = TriggerContext.AFTER_UNDELETE;
        }
    }

    // increment the loop count
    @TestVisible
    private void addToLoopCount() {
        String handlerName = getHandlerName();
        if(MP_Common_TriggerHandler.loopCountMap.containsKey(handlerName)) {
            Boolean exceeded = MP_Common_TriggerHandler.loopCountMap.get(handlerName).increment();
            if(exceeded) {
                Integer max = MP_Common_TriggerHandler.loopCountMap.get(handlerName).max;
                throw new TriggerHandlerException('Maximum loop count of ' + String.valueOf(max) 
                        + ' reached in ' + handlerName);
            }
        }
    }

    // make sure this trigger should continue to run
    @TestVisible
    private Boolean validateRun() {
        if(!this.isTriggerExecuting || this.context == null) {
            System.Debug('MP_Common_TriggerHandler :  Trigger handler called outside of Trigger execution : trigger ' 
                        + getHandlerName() + ' in context ' + this.context);
            return false;
        }
        if(MP_Common_TriggerHandler.bypassedHandlers.contains(getHandlerName())) {
            System.Debug('MP_Common_TriggerHandler :  bypassed : trigger ' + getHandlerName() 
                            + ' in context ' + this.context);
            return false;
        }
        if(MP_Common_TriggerHandler.loopCountMap.containsKey(getHandlerName())) {
            if(MP_Common_TriggerHandler.loopCountMap.get(getHandlerName()).max  <=  MP_Common_TriggerHandler.loopCountMap.get(getHandlerName()).count) {
                System.Debug('MP_Common_TriggerHandler :  loopCountMaxed on iteration '
                            + MP_Common_TriggerHandler.loopCountMap.get(getHandlerName()).count
                            + ' : trigger ' + getHandlerName() + ' in context ' + this.context );
                return false;
            }
        }
        return true;
    }

    @TestVisible
    private String getHandlerName() {
        return String.valueOf(this).substring(0,String.valueOf(this).indexOf(':'));
    }

    /***************************************
     * context methods
     ***************************************/

    // context-specific methods for override
    @TestVisible
    protected virtual void beforeInsert(){}
    @TestVisible
    protected virtual void beforeUpdate(){}
    @TestVisible
    protected virtual void beforeDelete(){}
    @TestVisible
    protected virtual void afterInsert(){}
    @TestVisible
    protected virtual void afterUpdate(){}
    @TestVisible
    protected virtual void afterDelete(){}
    @TestVisible
    protected virtual void afterUndelete(){}

    /***************************************
     * inner classes
     ***************************************/

    // inner class for managing the loop count per handler
    @TestVisible
    private class LoopCount {
        private Integer max;
        private Integer count;

        public LoopCount() {
            this.max = 5;
            this.count = 0;
        }

        public LoopCount(Integer max) {
            this.max = max;
            this.count = 0;
        }

        public Boolean increment() {
            this.count++;
            return this.exceeded();
        }

        public Boolean exceeded() {
            if(this.max < 0) return false;
            if(this.count > this.max) {
                return true;
            }
            return false;
        }

        public Integer getMax() {
            return this.max;
        }

        public Integer getCount() {
            return this.count;
        }

        public void setMax(Integer max) {
            this.max = max;
        }
    }

    @TestVisible
    private void setupTriggerSentries() {

        triggerSentries = [SELECT 
                                SObject__c,
                                Function_Name__c 
                            FROM 
                                MP_Trigger_Control__mdt 
                            WHERE 
                                Disable__c = TRUE];
    }
    
    // possible trigger contexts
    @TestVisible
    private enum TriggerContext {
        BEFORE_INSERT, 
        BEFORE_UPDATE, 
        BEFORE_DELETE,
        AFTER_INSERT, 
        AFTER_UPDATE, 
        AFTER_DELETE,
        AFTER_UNDELETE
    }

    // exception class
    public class TriggerHandlerException extends Exception {

    }

}
@isTest
private class MP_Common_TriggerHandler_Test {

    // Dummy handler to test execution logic
    private class TestTriggerHandler extends MP_Common_TriggerHandler {
        public Boolean beforeInsertCalled = false;
        public Boolean afterInsertCalled = false;

        protected override void beforeInsert() {
            beforeInsertCalled = true;
            System.debug('beforeInsert executed');
        }

        protected override void afterInsert() {
            afterInsertCalled = true;
            System.debug('afterInsert executed');
        }
    }

    @isTest
    static void testBeforeInsertRun() {
        

        // Create test data
        Account acc = new Account(Name = 'Test Account');
        
        Test.startTest();
        insert acc;
        Test.stopTest();
    }

    @isTest
    static void testRunMethodInBeforeInsertContext() {
        Test.startTest();

        // Instantiate and override trigger context manually
        TestTriggerHandler handler = new TestTriggerHandler();
        handler.setTriggerContext('before insert', true);
        handler.run();

        System.assert(handler.beforeInsertCalled, 'beforeInsert should be called');
        Test.stopTest();
    }

    @isTest
    static void testBypassHandler() {
        Test.startTest();

        TestTriggerHandler handler = new TestTriggerHandler();
        handler.setTriggerContext('before insert', true);

        // Bypass handler
        MP_Common_TriggerHandler.bypass(handler.getHandlerName());

        handler.run();  // Should not call beforeInsert
        System.assertEquals(false, handler.beforeInsertCalled, 'Handler should be bypassed');

        // Clear bypass for cleanup
        MP_Common_TriggerHandler.clearBypass(handler.getHandlerName());

        Test.stopTest();
    }

    @isTest
    static void testPassControlLogic() {
        MP_Common_TriggerHandler handler = new TestTriggerHandler();
        // You'd usually insert MP_Trigger_Control__mdt records here,
        // but as it's hard to do in tests without special deployment setup,
        // this method remains unverified unless metadata is included via CI/CD.
        Boolean result = handler.passControl('DummyObject', 'DummyFunction');
        System.assertEquals(true, result, 'Pass control should return true by default');
    }
}
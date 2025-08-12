@isTest
public class MP_BamboraWebhookTest {
  @TestSetup
  static void setupTestData() {
    RegulatoryAuthorizationType licenseType = new RegulatoryAuthorizationType(
      Name = 'Standard License'
    );
    insert licenseType;

    Contact applicant = new Contact(
      FirstName = 'TestFirstName',
      LastName = 'TestLastName',
      Email = 'test@test.com');
      insert applicant;

    BusinessLicenseApplication app = new BusinessLicenseApplication(
      AppliedDate = Date.today(),
      LicenseTypeId = licenseType.Id,
      Category = 'TestCategory',
      Status = 'Draft',
      applicantId = applicant.Id
    );
    insert app;

    RegulatoryTrxnFee testFee = new RegulatoryTrxnFee(
      ParentRecordId = app.Id,
      status = 'DUE'
    );
    insert testFee;
    List<RegulatoryTrxnFeeItem> feeItems = new List<RegulatoryTrxnFeeItem>();
    for (Integer i = 1; i <= 3; i++) {
      feeItems.add(
        new RegulatoryTrxnFeeItem(
          Name = 'Test Fee Item ' + i,
          FeeAmount = 75.00 + (i * 5.00),
          RegulatoryTrxnFeeId = testFee.Id
        )
      );
    }
    insert feeItems;

    MP_PaymentReceipt__c existingReceipt = new MP_PaymentReceipt__c(
      RegulatoryTrxnFeeId__c = testFee.Id,
      Status__c = 'In Progress',
      Total_Amount__c = 100.00,
      Payment_Method__c = 'Credit Card'
    );
    insert existingReceipt;
  }

  @isTest
  static void testHandleWebhook_NewPaymentReceipt_Approved() {
    
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/bambora/webhook';
    req.httpMethod = 'POST';
    req.params.put('trnOrderNumber', testFee.Id);
    req.params.put('trnId', 'TXN123456789');
    req.params.put('trnApproved', '1');
    req.params.put('trnAmount', '250.50');
    req.params.put('trnDate', '8%2F15%2F2024+2%3A30%3A45+PM');

    RestContext.request = req;

    
    Test.startTest();
    MP_BamboraWebhook.handleWebhook();
    Test.stopTest();

    
    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT
        Id,
        Status__c,
        External_Transaction_ID__c,
        Payment_Method__c,
        Payment_Date__c,
        Total_Amount__c,
        RegulatoryTrxnFeeId__c
      FROM MP_PaymentReceipt__c
      WHERE External_Transaction_ID__c = 'TXN123456789'
    ];

    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create one payment receipt'
    );
    MP_PaymentReceipt__c receipt = createdReceipts[0];
    System.assertEquals(
      'Received',
      receipt.Status__c,
      'Status should be Received'
    );
    System.assertEquals(
      'TXN123456789',
      receipt.External_Transaction_ID__c,
      'Transaction ID should match'
    );
    System.assertEquals(
      'Credit Card',
      receipt.Payment_Method__c,
      'Payment method should be Credit Card'
    );
    System.assertEquals(250.50, receipt.Total_Amount__c, 'Amount should match');
    System.assertEquals(
      testFee.Id,
      receipt.RegulatoryTrxnFeeId__c,
      'Should link to regulatory fee'
    );
    System.assertNotEquals(
      null,
      receipt.Payment_Date__c,
      'Payment date should be set'
    );

    List<MP_Payment_Allocation__c> allocations = [
      SELECT
        Id,
        Payment_Receipt__c,
        RegulatoryTxnFeeItemId__c,
        Allocated_Amount__c
      FROM MP_Payment_Allocation__c
      WHERE Payment_Receipt__c = :receipt.Id
    ];

    System.assertEquals(
      3,
      allocations.size(),
      'Should create allocation for each fee item'
    );

    List<RegulatoryTrxnFeeItem> feeItems = [
      SELECT Id, FeeAmount
      FROM RegulatoryTrxnFeeItem
      WHERE RegulatoryTrxnFeeId = :testFee.Id
      ORDER BY FeeAmount
    ];

    Map<Id, Decimal> feeItemAmounts = new Map<Id, Decimal>();
    for (RegulatoryTrxnFeeItem item : feeItems) {
      feeItemAmounts.put(item.Id, item.FeeAmount);
    }

    for (MP_Payment_Allocation__c allocation : allocations) {
      System.assertEquals(
        feeItemAmounts.get(allocation.RegulatoryTxnFeeItemId__c),
        allocation.Allocated_Amount__c,
        'Allocation amount should match fee item amount'
      );
    }
  }

  @isTest
  static void testHandleWebhook_NewPaymentReceipt_Declined() {
    
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/bambora/webhook';
    req.httpMethod = 'POST';
    req.params.put('trnOrderNumber', testFee.Id);
    req.params.put('trnId', 'TXN987654321');
    req.params.put('trnApproved', '0');
    req.params.put('trnAmount', '250.50');
    req.params.put('trnDate', '8%2F15%2F2024+10%3A15%3A30+AM');

    RestContext.request = req;

    
    Test.startTest();
    MP_BamboraWebhook.handleWebhook();
    Test.stopTest();

    
    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT Id, Status__c, External_Transaction_ID__c
      FROM MP_PaymentReceipt__c
      WHERE External_Transaction_ID__c = 'TXN987654321'
    ];

    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create one payment receipt'
    );
    System.assertEquals(
      'Failed',
      createdReceipts[0].Status__c,
      'Status should be Failed'
    );

    List<MP_Payment_Allocation__c> allocations = [
      SELECT Id
      FROM MP_Payment_Allocation__c
      WHERE Payment_Receipt__c = :createdReceipts[0].Id
    ];

    System.assertEquals(
      0,
      allocations.size(),
      'Should not create allocations for failed payment'
    );
  }

  @isTest
  static void testBamboraToDatetime_ValidFormats() {
    // Test various valid date formats
    Test.startTest();

    // Test PM time
    Datetime result1 = MP_BamboraWebhook.bamboraToDatetime(
      '8%2F15%2F2024+2%3A30%3A45+PM'
    );
    System.assertNotEquals(null, result1, 'Should parse PM time correctly');

    // Test AM time
    Datetime result2 = MP_BamboraWebhook.bamboraToDatetime(
      '8%2F15%2F2024+10%3A15%3A30+AM'
    );
    System.assertNotEquals(null, result2, 'Should parse AM time correctly');

    // Test 12 PM (noon)
    Datetime result3 = MP_BamboraWebhook.bamboraToDatetime(
      '8%2F15%2F2024+12%3A00%3A00+PM'
    );
    System.assertNotEquals(null, result3, 'Should parse 12 PM correctly');

    // Test 12 AM (midnight)
    Datetime result4 = MP_BamboraWebhook.bamboraToDatetime(
      '8%2F15%2F2024+12%3A00%3A00+AM'
    );
    System.assertNotEquals(null, result4, 'Should parse 12 AM correctly');

    // Test without AM/PM (24-hour format)
    Datetime result5 = MP_BamboraWebhook.bamboraToDatetime(
      '8%2F15%2F2024+14%3A30%3A45'
    );
    System.assertNotEquals(
      null,
      result5,
      'Should parse 24-hour format correctly'
    );

    Test.stopTest();
  }

  @isTest
  static void testBamboraToDatetime_InvalidFormats() {
    Test.startTest();

    // Test null/blank input
    System.assertEquals(
      null,
      MP_BamboraWebhook.bamboraToDatetime(null),
      'Should return null for null input'
    );
    System.assertEquals(
      null,
      MP_BamboraWebhook.bamboraToDatetime(''),
      'Should return null for empty string'
    );
    System.assertEquals(
      null,
      MP_BamboraWebhook.bamboraToDatetime('   '),
      'Should return null for whitespace'
    );

    // Test malformed input
    System.assertEquals(
      null,
      MP_BamboraWebhook.bamboraToDatetime('invalid'),
      'Should return null for invalid format'
    );
    System.assertEquals(
      null,
      MP_BamboraWebhook.bamboraToDatetime('8/15/2024'),
      'Should return null for date only'
    );

    Test.stopTest();
  }

  @isTest
  static void testMapStatus_AllCodes() {
    Test.startTest();

    // Test all status codes
    System.assertEquals(
      'Received',
      MP_BamboraWebhook.mapStatus('1'),
      'Code 1 should map to Received'
    );
    System.assertEquals(
      'Failed',
      MP_BamboraWebhook.mapStatus('0'),
      'Code 0 should map to Failed'
    );
    System.assertEquals(
      'In Progress',
      MP_BamboraWebhook.mapStatus('2'),
      'Code 2 should map to In Progress'
    );
    System.assertEquals(
      'Failed',
      MP_BamboraWebhook.mapStatus('3'),
      'Code 3 should map to Failed'
    );
    System.assertEquals(
      'Failed',
      MP_BamboraWebhook.mapStatus('999'),
      'Unknown code should map to Failed'
    );
    System.assertEquals(
      'Failed',
      MP_BamboraWebhook.mapStatus(null),
      'Null code should map to Failed'
    );
    System.assertEquals(
      'Failed',
      MP_BamboraWebhook.mapStatus(''),
      'Empty code should map to Failed'
    );

    Test.stopTest();
  }

  @isTest
  static void testGetObjectName() {
    
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];
    MP_PaymentReceipt__c testReceipt = [
      SELECT Id
      FROM MP_PaymentReceipt__c
      LIMIT 1
    ];

    Test.startTest();

    System.assertEquals(
      'RegulatoryTrxnFee',
      MP_BamboraWebhook.getObjectName(testFee.Id),
      'Should return correct object name for RegulatoryTrxnFee'
    );
    System.assertEquals(
      'MP_PaymentReceipt__c',
      MP_BamboraWebhook.getObjectName(testReceipt.Id),
      'Should return correct object name for MP_PaymentReceipt__c'
    );

    Test.stopTest();
  }

  @isTest
  static void testHandleWebhook_NullAmount() {
    
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/bambora/webhook';
    req.httpMethod = 'POST';
    req.params.put('trnOrderNumber', testFee.Id);
    req.params.put('trnId', 'TXN_NULL_AMOUNT');
    req.params.put('trnApproved', '1');
    req.params.put('trnAmount', ''); // Empty amount
    req.params.put('trnDate', '8%2F15%2F2024+5%3A00%3A00+PM');
    RestContext.request = req;

    
    Test.startTest();
    MP_BamboraWebhook.handleWebhook();
    Test.stopTest();

    
    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT Id, Total_Amount__c
      FROM MP_PaymentReceipt__c
      WHERE External_Transaction_ID__c = 'TXN_NULL_AMOUNT'
    ];

    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create payment receipt'
    );
    System.assertEquals(
      null,
      createdReceipts[0].Total_Amount__c,
      'Amount should be null for empty string'
    );
  }

  @isTest
  static void testHandleWebhook_NoFeeItems() {

    BusinessLicenseApplication app = [
      SELECT Id
      FROM BusinessLicenseApplication
      LIMIT 1
    ];

    RegulatoryTrxnFee emptyFee = new RegulatoryTrxnFee(
      ParentRecordId = app.Id,
      Status = 'DUE'
    );
    insert emptyFee;

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/bambora/webhook';
    req.httpMethod = 'POST';
    req.params.put('trnOrderNumber', emptyFee.Id);
    req.params.put('trnId', 'TXN_NO_ITEMS');
    req.params.put('trnApproved', '1');
    req.params.put('trnAmount', '100.00');
    req.params.put('trnDate', '8%2F15%2F2024+6%3A00%3A00+PM');

    RestContext.request = req;

    
    Test.startTest();
    MP_BamboraWebhook.handleWebhook();
    Test.stopTest();

    
    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT Id, Status__c
      FROM MP_PaymentReceipt__c
      WHERE External_Transaction_ID__c = 'TXN_NO_ITEMS'
    ];

    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create payment receipt'
    );
    System.assertEquals(
      'Received',
      createdReceipts[0].Status__c,
      'Should still be received status'
    );

    // Verify no allocations created
    List<MP_Payment_Allocation__c> allocations = [
      SELECT Id
      FROM MP_Payment_Allocation__c
      WHERE Payment_Receipt__c = :createdReceipts[0].Id
    ];

    System.assertEquals(
      0,
      allocations.size(),
      'Should not create allocations when no fee items exist'
    );
  }

  @isTest
  static void testHandleWebhook_BulkFeeItems() {
    BusinessLicenseApplication app = [
      SELECT Id
      FROM BusinessLicenseApplication
      LIMIT 1
    ];

    RegulatoryTrxnFee bulkFee = new RegulatoryTrxnFee(
      ParentRecordId = app.Id,
      Status = 'DUE'
    );
    insert bulkFee;

    List<RegulatoryTrxnFeeItem> bulkFeeItems = new List<RegulatoryTrxnFeeItem>();
    for (Integer i = 1; i <= 100; i++) {
      bulkFeeItems.add(
        new RegulatoryTrxnFeeItem(
          Name = 'Bulk Fee Item ' + i,
          FeeAmount = 20.00,
          RegulatoryTrxnFeeId = bulkFee.Id
        )
      );
    }
    insert bulkFeeItems;

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/bambora/webhook';
    req.httpMethod = 'POST';
    req.params.put('trnOrderNumber', bulkFee.Id);
    req.params.put('trnId', 'TXN_BULK_TEST');
    req.params.put('trnApproved', '1');
    req.params.put('trnAmount', '2000.00');
    req.params.put('trnDate', '8%2F15%2F2024+7%3A00%3A00+PM');

    RestContext.request = req;

    
    Test.startTest();
    MP_BamboraWebhook.handleWebhook();
    Test.stopTest();

    
    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT Id
      FROM MP_PaymentReceipt__c
      WHERE External_Transaction_ID__c = 'TXN_BULK_TEST'
    ];

    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create one payment receipt'
    );

    // Verify all allocations were created
    List<MP_Payment_Allocation__c> allocations = [
      SELECT Id, Allocated_Amount__c
      FROM MP_Payment_Allocation__c
      WHERE Payment_Receipt__c = :createdReceipts[0].Id
    ];

    System.assertEquals(
      100,
      allocations.size(),
      'Should create allocation for all 100 fee items'
    );

    for (MP_Payment_Allocation__c allocation : allocations) {
      System.assertEquals(
        20.00,
        allocation.Allocated_Amount__c,
        'Each allocation should be 20.00'
      );
    }
  }
}
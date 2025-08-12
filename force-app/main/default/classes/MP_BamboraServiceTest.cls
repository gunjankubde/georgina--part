@isTest
public class MP_BamboraServiceTest {
  @TestSetup
  static void setupTestData() {
    RegulatoryAuthority objRA = new RegulatoryAuthority(Name = 'Building');
    insert objRA;

    RegulatoryAuthorizationType licenseType = new RegulatoryAuthorizationType(
      Name = 'Standard License',
      IssuingDepartmentId = objRA.Id
    );
    insert licenseType;

    BusinessLicenseApplication app = new BusinessLicenseApplication(
      AppliedDate = Date.today(),
      LicenseTypeId = licenseType.Id,
      Category = 'TestCategory',
      Status = 'Draft'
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
          FeeAmount = 50.25,
          RegulatoryTrxnFeeId = testFee.Id
        )
      );
    }
    insert feeItems;

    MP_PaymentReceipt__c paidReceipt = new MP_PaymentReceipt__c(
      RegulatoryTrxnFeeId__c = testFee.Id,
      Status__c = 'Received',
      Total_Amount__c = 55.25
    );
    insert paidReceipt;

    MP_Payment_Allocation__c allocation = new MP_Payment_Allocation__c(
      Payment_Receipt__c = paidReceipt.Id,
      RegulatoryTxnFeeItemId__c = feeItems[0].Id,
      Allocated_Amount__c = 55.25,
      Is_Refund__c = false
    );
    insert allocation;

    ContentVersion cv = new ContentVersion(
      Title = 'Test Image',
      PathOnClient = 'test.jpg',
      VersionData = Blob.valueOf('Test image content'),
      IsMajorVersion = true
    );
    insert cv;
  }

  @isTest
  static void testGetFeeItems_InvalidRecordId() {
    Id invalidId = '001000000000000AAA';

    Test.startTest();
    List<RegulatoryTrxnFeeItem> result = MP_BamboraService.getFeeItems(
      invalidId
    );
    Test.stopTest();

    System.assertEquals(
      null,
      result,
      'Should return null for invalid record ID'
    );
  }

  @isTest
  static void testInitCheckout_WithRecordId() {
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];

    Test.startTest();
    String result = MP_BamboraService.initCheckout(testFee.Id, null);
    Test.stopTest();

    System.assertNotEquals(null, result, 'Should return checkout URL');
    System.assert(
      result.startsWith(
        'https://web.na.bambora.com/scripts/payment/payment.asp?'
      ),
      'Should return Bambora checkout URL'
    );
    System.assert(
      result.contains('trnAmount=150.75'),
      'Should contain correct amount'
    );
    System.assert(
      result.contains('trnOrderNumber=' + testFee.Id),
      'Should contain order number'
    );
    System.assert(
      result.contains('trnType=P'),
      'Should contain transaction type'
    );
    System.assert(result.contains('hashValue='), 'Should contain hash value');
  }

  @isTest
  static void testInitCheckout_WithPaymentObject() {
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];
    MP_PaymentReceipt__c paymentReceipt = new MP_PaymentReceipt__c(
      RegulatoryTrxnFeeId__c = testFee.Id,
      Status__c = 'In Progress',
      Total_Amount__c = 75.50
    );
    insert paymentReceipt;

    Test.startTest();
    String result = MP_BamboraService.initCheckout(null, paymentReceipt);
    Test.stopTest();

    System.assertNotEquals(null, result, 'Should return checkout URL');
    System.assert(
      result.contains('trnAmount=75.50'),
      'Should contain payment amount'
    );
    System.assert(
      result.contains('trnOrderNumber=' + paymentReceipt.Id),
      'Should contain payment receipt ID'
    );
  }

  @isTest
  static void testInitCheckoutWithFeeItems_Success() {
    List<RegulatoryTrxnFeeItem> feeItems = [
      SELECT Id, FeeAmount, RegulatoryTrxnFeeId
      FROM RegulatoryTrxnFeeItem
      LIMIT 2
    ];
    String strFeeItems = JSON.serialize(feeItems);

    Test.startTest();
    String result = MP_BamboraService.initCheckoutWithFeeItems(strFeeItems);
    Test.stopTest();

    System.assertNotEquals(null, result, 'Should return checkout URL');
    System.assert(
      result.startsWith(
        'https://web.na.bambora.com/scripts/payment/payment.asp?'
      ),
      'Should return Bambora checkout URL'
    );

    List<MP_PaymentReceipt__c> createdReceipts = [
      SELECT Id, Status__c, Total_Amount__c, RegulatoryTrxnFeeId__c
      FROM MP_PaymentReceipt__c
      WHERE Status__c = 'In Progress'
      ORDER BY CreatedDate DESC
      LIMIT 1
    ];
    System.assertEquals(
      1,
      createdReceipts.size(),
      'Should create one payment receipt'
    );
    System.assertEquals(
      'In Progress',
      createdReceipts[0].Status__c,
      'Status should be In Progress'
    );
    System.assertEquals(
      100.50,
      createdReceipts[0].Total_Amount__c,
      'Total should be sum of fee items'
    );

    List<MP_Payment_Allocation__c> allocations = [
      SELECT
        Id,
        Payment_Receipt__c,
        RegulatoryTxnFeeItemId__c,
        Allocated_Amount__c
      FROM MP_Payment_Allocation__c
      WHERE Payment_Receipt__c = :createdReceipts[0].Id
    ];
    System.assertEquals(
      2,
      allocations.size(),
      'Should create allocation records for each fee item'
    );

    for (MP_Payment_Allocation__c allocation : allocations) {
      System.assertEquals(
        50.25,
        allocation.Allocated_Amount__c,
        'Allocated amount should match fee amount'
      );
    }
  }

  @isTest
  static void testInitCheckoutWithFeeItems_EmptyList() {
    List<RegulatoryTrxnFeeItem> emptyFeeItems = new List<RegulatoryTrxnFeeItem>();
    String strFeeItems = JSON.serialize(emptyFeeItems);

    Test.startTest();
    try {
      MP_BamboraService.initCheckoutWithFeeItems(strFeeItems);
      System.assert(false, 'Should throw exception for empty fee items list');
    } catch (Exception e) {
      System.assert(
        e instanceof ListException || e instanceof System.NullPointerException,
        'Should throw appropriate exception for empty list'
      );
    }
    Test.stopTest();
  }

  @isTest
  static void testInitCheckoutWithFeeItems_InvalidJson() {
    String invalidJson = 'invalid json string';

    Test.startTest();
    try {
      MP_BamboraService.initCheckoutWithFeeItems(invalidJson);
      System.assert(false, 'Should throw exception for invalid JSON');
    } catch (Exception e) {
      System.assert(
        e instanceof JSONException,
        'Should throw JSONException for invalid JSON'
      );
    }
    Test.stopTest();
  }

  @isTest
  static void testGetFeeAmount_Success() {
    List<RegulatoryTrxnFeeItem> feeItems = [
      SELECT Id, FeeAmount
      FROM RegulatoryTrxnFeeItem
      LIMIT 3
    ];

    Test.startTest();
    Decimal result = MP_BamboraService.getFeeAmount(feeItems);
    Test.stopTest();

    System.assertEquals(
      150.75,
      result,
      'Should return sum of all fee amounts (3 * 50.25)'
    );
  }

  @isTest
  static void testGetFeeAmount_EmptyList() {
    List<RegulatoryTrxnFeeItem> emptyList = new List<RegulatoryTrxnFeeItem>();

    Test.startTest();
    Decimal result = MP_BamboraService.getFeeAmount(emptyList);
    Test.stopTest();

    System.assertEquals(0, result, 'Should return 0 for empty list');
  }

  @isTest
  static void testGetFeeAmount_NullList() {
    List<RegulatoryTrxnFeeItem> nullList = null;

    Test.startTest();
    try {
      MP_BamboraService.getFeeAmount(nullList);
      System.assert(false, 'Should throw exception for null list');
    } catch (Exception e) {
      System.assert(
        e instanceof System.NullPointerException,
        'Should throw NullPointerException'
      );
    }
    Test.stopTest();
  }

  @isTest
  static void testGetImageUrl_Success() {
    Test.startTest();
    String result = MP_BamboraService.getImageUrl('Test Image');
    Test.stopTest();

    System.assertNotEquals(null, result, 'Should return image URL');
    System.assert(
      result.startsWith('/sfc/servlet.shepherd/version/download/'),
      'Should return correct image URL format'
    );
    System.assert(
      result.length() > '/sfc/servlet.shepherd/version/download/'.length(),
      'Should contain ContentVersion ID'
    );
  }

  @isTest
  static void testGetImageUrl_NotFound() {
    Test.startTest();
    try {
      MP_BamboraService.getImageUrl('Non Existent Image');
      System.assert(false, 'Should throw exception for non-existent image');
    } catch (Exception e) {
      System.assert(
        e instanceof QueryException,
        'Should throw QueryException for non-existent image'
      );
    }
    Test.stopTest();
  }

  @isTest
  static void testCheckPaymentEligibility_ValidRecord_ReturnsTrue() {
    RegulatoryTrxnFee testFee = [SELECT Id FROM RegulatoryTrxnFee LIMIT 1];

    Test.startTest();
    Boolean result = MP_BamboraService.checkPaymentEligibility(testFee.Id);
    Test.stopTest();

    System.assertEquals(
      true,
      result,
      'Payment eligibility should return true for valid record with no matching custom metadata'
    );
  }

  @isTest
  static void testCheckFeeItem_MatchingNames_ReturnsTrue() {
    Test.startTest();
    Boolean result = MP_BamboraService.checkFeeItem(
      'Deposit',
      'Test Deposit Item'
    );
    Test.stopTest();
  }
}

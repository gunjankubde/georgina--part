/**
 * @File Name : MP_BamboraService.cls
 * @Description :
 * @Author : Harshal
 * @Last Modified By : Harshal
 * @Last Modified On : June 22, 2025
 * @Modification Log :
 *==============================================================================
 * Ver | Date | Author | Modification
 *==============================================================================
 * 1.0 | June 22, 2025 | Harshal | Initial Version
 **/

global without sharing class MP_BamboraService {
  @AuraEnabled
  public static Boolean checkPaymentEligibility(Id recordId) {
    Map<String, Payment_Eligibility__mdt> mapPaymentEligibility = Payment_Eligibility__mdt.getAll();

    if (recordId == null) {
      throw new AuraHandledException('Invalid record ID');
    }

    RegulatoryTrxnFee objFee = [
      SELECT Id, ParentRecordId, TotalFeeAmount
      FROM RegulatoryTrxnFee
      WHERE Id = :recordId
    ];

    if (objFee == null) {
      throw new AuraHandledException('No Fee record found');
    }

    list<RegulatoryTrxnFeeItem> lstFeeItems = [
      SELECT
        Id,
        Name,
        FeeAmount,
        Tax_Amount__c,
        Total_Amount__c,
        RegulatoryTrxnFeeId
      FROM RegulatoryTrxnFeeItem
      WHERE RegulatoryTrxnFeeId = :recordId
    ];

    if (lstFeeItems == null || lstFeeItems.isEmpty()) {
      throw new AuraHandledException('No Fee Items found');
    }

    BusinessLicenseApplication objApplication = [
      SELECT
        Id,
        LicenseType.IssuingDepartment.Name
      FROM BusinessLicenseApplication
      WHERE Id = :objFee.ParentRecordId
    ];

    if (
      objApplication == null ||
      objApplication.LicenseType.IssuingDepartment.Name == null
    ) {
      throw new AuraHandledException(
        'No Application record or IssuingDepartment found'
      );
    }

    if (mapPaymentEligibility != null && !mapPaymentEligibility.isEmpty()) {
      for (Payment_Eligibility__mdt objPE : mapPaymentEligibility.Values()) {
        if (objPE.Label == objApplication.LicenseType.IssuingDepartment.Name) {
          for (RegulatoryTrxnFeeItem objFI : lstFeeItems) {
            if (
              checkFeeItem(objPE.Fee_Item_Name__c, objFI.Name) ||
              (objFee.TotalFeeAmount > objPE.Total_Permit_Invoices_Value__c)
            ) {
              return false;
            }
          }
        }
      }
    }
    return true;
  }

  @TestVisible
  private static Boolean checkFeeItem(
    String strFeeItemList,
    String strFeeItemName
  ) {
    List<String> strFeeItemsToExclude = strFeeItemList.split(';');
    System.debug('strFeeItemsToExclude ' + strFeeItemsToExclude);

    for (String strFeeItem : strFeeItemsToExclude) {
      if ((strFeeItemName.containsIgnoreCase(strFeeItem))) {
        return true;
      }
    }
    return false;
  }

  @AuraEnabled
  public static list<RegulatoryTrxnFeeItem> getFeeItems(Id recordId) {
    try {
      Set<Id> setPaidFeeItemIds = new Set<Id>();
      for (MP_Payment_Allocation__c objPaymentAllocation : [
        SELECT Id, RegulatoryTxnFeeItemId__c
        FROM MP_Payment_Allocation__c
        WHERE
          Payment_Receipt__c IN (
            SELECT Id
            FROM MP_PaymentReceipt__c
            WHERE RegulatoryTrxnFeeId__c = :recordId AND Status__c = 'Received'
          )
          AND Is_Refund__c = FALSE
      ]) {
        setPaidFeeItemIds.add(objPaymentAllocation.RegulatoryTxnFeeItemId__c);
      }

      list<RegulatoryTrxnFeeItem> lstFeeItems = [
        SELECT
          Id,
          Name,
          FeeAmount,
          Tax_Amount__c,
          Total_Amount__c,
          RegulatoryTrxnFeeId
        FROM RegulatoryTrxnFeeItem
        WHERE RegulatoryTrxnFeeId = :recordId AND Id NOT IN :setPaidFeeItemIds
      ];

      return (lstFeeItems != null && !lstFeeItems.isEmpty())
        ? lstFeeItems
        : null;
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled(cacheable=false)
  public static String initCheckout(
    Id recordId,
    MP_PaymentReceipt__c objPayment
  ) {
    String amountStr;
    String orderId;
    if (recordId != null) {
      RegulatoryTrxnFee fee = [
        SELECT Id, Total_Amount__c, Name
        FROM RegulatoryTrxnFee
        WHERE Id = :recordId
        LIMIT 1
      ];
      orderId = fee.Id;
      amountStr = String.valueOf(fee.Total_Amount__c.setScale(2));
    } else if (objPayment != null) {
      orderId = objPayment.Id;
      amountStr = String.valueOf(objPayment.Total_Amount__c.setScale(2));
    }

    Bambora_Settings__mdt cfg = Bambora_Settings__mdt.getInstance('Default');
    Datetime expiry = Datetime.now().addMinutes(15);

    String qs =
      'merchant_id=' +
      cfg.Merchant_Id__c +
      '&trnAmount=' +
      amountStr +
      '&trnType=P' + // P = Purchase
      '&trnOrderNumber=' +
      orderId +
      '&approvedPage=' +
      EncodingUtil.urlEncode(cfg.Approved_Redirect__c, 'UTF-8') +
      '&declinedPage=' +
      EncodingUtil.urlEncode(cfg.Declined_Redirect__c, 'UTF-8') +
      '&hashExpiry=' +
      expiry.format('yyyyMMddHHmm', 'America/Vancouver');

    Blob hash = Crypto.generateDigest(
      'SHA1',
      Blob.valueOf(qs + cfg.Checkout_Hash_Key__c)
    );
    String hashHex = EncodingUtil.convertToHex(hash).toUpperCase();

    return cfg.Initialization_URL__c +
      qs +
      '&hashValue=' +
      hashHex;
  }

  @AuraEnabled(cacheable=false)
  public static String initCheckoutWithFeeItems(String strfeeItems) {
    List<RegulatoryTrxnFeeItem> feeItems = (List<RegulatoryTrxnFeeItem>) JSON.deserialize(
      strfeeItems,
      List<RegulatoryTrxnFeeItem>.class
    );

    MP_PaymentReceipt__c objPayment = new MP_PaymentReceipt__c(
      RegulatoryTrxnFeeId__c = feeItems[0].RegulatoryTrxnFeeId,
      Status__c = 'In Progress',
      Total_Amount__c = getFeeAmount(feeItems)
    );

    insert objPayment;

    List<MP_Payment_Allocation__c> lstPayAllocation;
    for (RegulatoryTrxnFeeItem objFeeItem : feeItems) {
      if (lstPayAllocation == null) {
        lstPayAllocation = new List<MP_Payment_Allocation__c>();
      }

      lstPayAllocation.add(
        new MP_Payment_Allocation__c(
          Payment_Receipt__c = objPayment.id,
          RegulatoryTxnFeeItemId__c = objFeeItem.Id,
          Allocated_Amount__c = objFeeItem.FeeAmount
        )
      );
    }

    if (!lstPayAllocation.isEmpty()) {
      insert lstPayAllocation;
    }

    return initCheckout(null, objPayment);
  }

  public static Decimal getFeeAmount(List<RegulatoryTrxnFeeItem> feeItems) {
    Decimal feeAmount = 0;
    for (RegulatoryTrxnFeeItem objFeeItem : feeItems) {
      feeAmount += objFeeItem.FeeAmount;
    }
    return feeAmount;
  }

  @AuraEnabled(cacheable=true)
  public static String getImageUrl(String name) {
    ContentVersion cv = [
      SELECT Id
      FROM ContentVersion
      WHERE Title = :name
      ORDER BY CreatedDate DESC
      LIMIT 1
    ];
    return '/sfc/servlet.shepherd/version/download/' + cv.Id;
  }
}

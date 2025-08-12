/**
 * @File Name : MP_BamboraWebhook.cls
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

@RestResource(urlMapping='/bambora/webhook')
global without sharing class MP_BamboraWebhook {
  @HttpPost
  global static void handleWebhook() {
    RestRequest req = RestContext.request;
    Map<String, String> p = req.params;

    String orderId = p.get('trnOrderNumber');
    String sObjectName = getObjectName(orderId);

    if (sObjectName == 'MP_PaymentReceipt__c') {
      String paymentStatus = mapStatus(p.get('trnApproved'));
      updatePaymentReceipt(orderId, p);
    } else {
      MP_PaymentReceipt__c rec = new MP_PaymentReceipt__c(
        RegulatoryTrxnFeeId__c = p.get('trnOrderNumber'),
        External_Transaction_ID__c = p.get('trnId'),
        Status__c = mapStatus(p.get('trnApproved')),
        Payment_Method__c = 'Credit Card',
        Payment_Date__c = bamboraToDatetime(p.get('trnDate')),
        Total_Amount__c = String.isBlank(p.get('trnAmount'))
          ? null
          : Decimal.valueOf((p.get('trnAmount')))
      );
      insert rec;

      if (rec.Status__c == 'Received') {
        List<MP_Payment_Allocation__c> lstPayAllocation;
        for (RegulatoryTrxnFeeItem objFeeItem : [
          SELECT Id, FeeAmount
          FROM RegulatoryTrxnFeeItem
          WHERE RegulatoryTrxnFeeId = :p.get('trnOrderNumber')
        ]) {
          if (lstPayAllocation == null) {
            lstPayAllocation = new List<MP_Payment_Allocation__c>();
          }

          lstPayAllocation.add(
            new MP_Payment_Allocation__c(
              Payment_Receipt__c = rec.id,
              RegulatoryTxnFeeItemId__c = objFeeItem.Id,
              Allocated_Amount__c = objFeeItem.FeeAmount
            )
          );
        }

        if (lstPayAllocation != null && !lstPayAllocation.isEmpty()) {
          insert lstPayAllocation;
        }
      }
    }
  }

  public static Datetime bamboraToDatetime(String trnDate) {
    if (String.isBlank(trnDate))
      return null;

    String decoded = EncodingUtil.urlDecode(trnDate, 'UTF-8').trim();

    List<String> parts = decoded.split('\\s+');
    if (parts.size() < 2)
      return null;

    List<String> dmy = parts[0].split('/');
    Integer mm = Integer.valueOf(dmy[0]);
    Integer dd = Integer.valueOf(dmy[1]);
    Integer yy = Integer.valueOf(dmy[2]);

    String timeToken = parts[1];
    List<String> hms = timeToken.split(':');
    Integer hh = Integer.valueOf(hms[0]);
    Integer mi = Integer.valueOf(hms[1]);
    Integer ss = Integer.valueOf(hms[2]);

    Boolean isPM = (parts.size() > 2 && parts[2].equalsIgnoreCase('PM'));
    if (isPM && hh != 12)
      hh += 12;
    if (!isPM && parts.size() > 2 && hh == 12)
      hh = 0;

    Date d = Date.newInstance(yy, mm, dd);
    Time t = Time.newInstance(hh, mi, ss, 0);

    Datetime local = Datetime.newInstance(d, t);

    TimeZone pt = TimeZone.getTimeZone('America/Vancouver');
    Integer offset = pt.getOffset(local) / 60000;
    Datetime utc = local.addMinutes(-offset);

    return utc;
  }

  @testvisible
  private static String mapStatus(String code) {
    switch on code {
      when '1' {
        return 'Received';
      }
      when '0' {
        return 'Failed';
      }
      when '2' {
        return 'In Progress';
      }
      when '3' {
        return 'Failed';
      }
      when else {
        return 'Failed';
      }
    }
  }

  public static String getObjectName(Id recordId) {
    return recordId.getSObjectType().getDescribe().getName();
  }

  public static void updatePaymentReceipt(
    String orderId,
    Map<String, String> payload
  ) {
    update new MP_PaymentReceipt__c(
      Id = orderId,
      Status__c = mapStatus(payload.get('trnApproved')),
      External_Transaction_ID__c = payload.get('trnId'),
      Payment_Method__c = (payload.get('payment_method') == 'CC') ? 'Credit Card' : 'Debit',
      Payment_Date__c = bamboraToDatetime(payload.get('trnDate'))
    );
  }
}
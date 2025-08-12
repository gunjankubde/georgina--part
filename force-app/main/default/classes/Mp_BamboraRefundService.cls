public without sharing class Mp_BamboraRefundService {
  /** Refund or void depending on the flag.
   *  @param trnId  — original Bambora transaction Id
   *  @param amount — Decimal dollars.cents, ≤ original amount
   *  @param asVoid — TRUE = try void, FALSE = refund
   */
  @AuraEnabled
  public static String reversePayment(String paymentReceiptId) {
    MP_PaymentReceipt__c objPayRep = [
      SELECT
        Id,
        Total_Amount__c,
        External_Transaction_ID__c,
        RegulatoryTrxnFeeId__c
      FROM MP_PaymentReceipt__c
      WHERE Id = :paymentReceiptId
      LIMIT 1
    ];
    System.debug('objPayRep ' + objPayRep);
    //String path = 'v1/payments/' + trnId + (asVoid ? '/void' : '/returns'); // Can be used to void the transaction before settlement

    if (objPayRep == null) {
      return 'failed';
    }

    String path =
      'v1/payments/' +
      objPayRep.External_Transaction_ID__c +
      '/returns';

    HttpRequest req = new HttpRequest();
    req.setEndpoint('callout:Bambora/' + path);
    req.setMethod('POST');
    req.setHeader('Content-Type', 'application/json');
    req.setBody(
      JSON.serialize(
        new Map<String, Object>{
          'amount' => objPayRep.Total_Amount__c,
          'order_number' => objPayRep.External_Transaction_ID__c
        }
      )
    );

    System.debug('req ' + req);

    HttpResponse res = new Http().send(req);
    System.debug('res ' + res);

    PaymentResponse pr = (PaymentResponse) JSON.deserialize(
      res.getBody(),
      PaymentResponse.class
    );
    System.debug('pr ' + pr);

    MP_PaymentReceipt__c rec = new MP_PaymentReceipt__c(
      RegulatoryTrxnFeeId__c = objPayRep.RegulatoryTrxnFeeId__c,
      External_Transaction_ID__c = pr.id,
      Status__c = pr.approved == '1' ? 'Refunded' : 'Failed',
      Payment_Date__c = toDatetime(pr.created),
      Total_Amount__c = pr.amount,
      Payment_Method__c = 'Credit Card',
      Refund_Payment_Receipt__c = objPayRep.Id
    );
    insert rec;

    if (rec.Status__c == 'Refunded') {
      List<MP_Payment_Allocation__c> lstPayAllocation;

      for (MP_Payment_Allocation__c objPA : [
        SELECT Id, Allocated_Amount__c, RegulatoryTxnFeeItemId__c
        FROM MP_Payment_Allocation__c
        WHERE Payment_Receipt__c = :objPayRep.Id
      ]) {
        if (lstPayAllocation == null) {
          lstPayAllocation = new List<MP_Payment_Allocation__c>();
        }

        lstPayAllocation.add(
          new MP_Payment_Allocation__c(
            Payment_Receipt__c = rec.id,
            RegulatoryTxnFeeItemId__c = objPA.RegulatoryTxnFeeItemId__c,
            Allocated_Amount__c = objPA.Allocated_Amount__c,
            Is_Refund__c = true
          )
        );
      }

      if (!lstPayAllocation.isEmpty()) {
        System.debug(
          'lstPayAllocation' +
            ' - ' +
            lstPayAllocation.size() +
            ' - ' +
            lstPayAllocation
        );
        insert lstPayAllocation;
      }
      return 'Success';
    } else {
      return 'Failed';
    }
  }

  public class PaymentResponse {
    public String id; // refund/void trnId
    public String approved; // "1" success, "0" fail
    public String messageText;
    public String created;
    public Decimal amount;
  }

  public static Datetime toDatetime(String iso) {
    if (String.isBlank(iso))
      return null;

    // 1 ▸ Replace the literal 'T' with a space
    String ts = iso.replace('T', ' '); // → "2025-06-26 04:49:52"

    // 2 ▸ Convert; valueOf expects "yyyy-MM-dd HH:mm:ss"
    Datetime local = Datetime.valueOf(ts);

    // 3 ▸ (optional) normalise to UTC for reporting
    //     Comment this block out if you prefer org-local times.
    TimeZone orgTz = UserInfo.getTimeZone();
    Integer offset = orgTz.getOffset(local) / 60000; // ms → minutes
    Datetime utc = local.addMinutes(-offset);

    return utc; // or return local if you want org-time
  }
}

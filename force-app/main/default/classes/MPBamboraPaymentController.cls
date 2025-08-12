public with sharing class MPBamboraPaymentController {
    public class PaymentResult {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public String transactionId;
        @AuraEnabled public String errorCode;
    }

    @AuraEnabled
    public static PaymentResult chargePayment(String token, Decimal amount, String nameOnCard, String cardType, String cardBrand) {
        PaymentResult result = new PaymentResult();
        if (String.isBlank(token) || amount == null) {
            result.success = false; result.message = 'Invalid payment parameters.'; return result;
        }
        try {
            Map<String,Object> body = new Map<String,Object>{
                'amount' => amount,
                'payment_method' => 'token',
                'token' => new Map<String,Object>{
                    'code' => token,
                    'name' => nameOnCard,
                    'complete' => true
                }
            };
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:Bambora/v1/payments');
            req.setMethod('POST');
            req.setHeader('Content-Type','application/json');
            req.setBody(JSON.serialize(body));

            Http http = new Http();
            HttpResponse res = http.send(req);
            Integer sc = res.getStatusCode();
            if (sc >= 200 && sc < 300) {
                Map<String,Object> resp = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
                result.success = true; result.message = 'Payment processed successfully.';
                if (resp.containsKey('id')) result.transactionId = String.valueOf(resp.get('id'));
            } else {
                Map<String,Object> err;
                try { err = (Map<String,Object>)JSON.deserializeUntyped(res.getBody()); } catch(Exception e){}
                result.success = false;
                result.message = (err != null && err.containsKey('message')) ? 'Payment failed: ' + String.valueOf(err.get('message')) : 'Payment failed with status ' + sc;
                if (err != null && err.containsKey('code')) result.errorCode = String.valueOf(err.get('code'));
            }
        } catch (Exception e) {
            result.success = false; result.message = 'Payment request error: ' + e.getMessage();
        }
        return result;
    }
}
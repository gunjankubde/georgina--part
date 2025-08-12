// mpBamboraCustomCheckout.js
import { LightningElement, track } from 'lwc';
//import chargePayment from '@salesforce/apex/MPBamboraPaymentController.chargePayment';

export default class MpBamboraCustomCheckout extends LightningElement {
  @track errorMessage = '';
  amount = 0;
  nameOnCard = '';

  async handlePay() {
    this.errorMessage = '';

    // optional: basic validations
/*     if (!this.nameOnCard) { this.errorMessage = 'Enter card holder name.'; return; }
    if (!this.amount || this.amount <= 0) { this.errorMessage = 'Enter a valid amount.'; return; } */

    try {
      // wait until the Aura host has mounted the fields
      await this.waitUntil(() => window._b_cc && window._b_mounted, 4000);

      const token = await this.createBamboraToken();
      console.log('[Bambora] token:', token);                // <-- logs the token
      // console.log('[Bambora] token length:', token?.length);

      // proceed with Apex (optional)
      // const res = await chargePayment({ token, amount: Number(this.amount), nameOnCard: this.nameOnCard });
      // console.log('[Bambora] Apex response:', res);
    } catch (e) {
      console.error('[Bambora] tokenization error:', e);
      this.errorMessage = e?.message || 'Payment fields not ready or card details invalid.';
    }
  }

  createBamboraToken() {
    return new Promise((resolve, reject) => {
      const cc = window._b_cc;
      if (!cc) return reject(new Error('Bambora client not ready'));
      cc.createToken((result) => {
        console.log('[Bambora] createToken result:', result); // raw result for debugging
        if (result?.error) reject(result.error);
        else resolve(result.token);
      });
    });
  }

  waitUntil(cond, timeout = 3000, step = 100) {
    return new Promise((resolve, reject) => {
      const start = Date.now();
      (function poll() {
        if (cond()) return resolve();
        if (Date.now() - start > timeout) return reject(new Error('timeout'));
        setTimeout(poll, step);
      })();
    });
  }
}
import { LightningElement, track } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
// EITHER use the CDN (remember CSP Trusted Sites for scripts)...
const BAMBORA_CDN = 'https://libs.na.bambora.com/customcheckout/1/customcheckout.js';
// ...OR your static resource path to the actual JS file inside the zip:
import BamboraCheckoutJS from '@salesforce/resourceUrl/BamboraCheckoutJS';
// const BAMBORA_JS = BamboraCheckoutBase + '/customcheckout/1/customcheckout.js';

import chargePayment from '@salesforce/apex/MPBamboraPaymentController.chargePayment';

export default class MpBamboraCustomCheckoutPage extends LightningElement {
  //static renderMode = 'light';

  @track amount = 0;
  @track cardType = 'Credit';
  @track cardBrand = 'Visa';
  @track nameOnCard = '';
  @track errorMessage = '';

  cardTypeOptions = [{ label: 'Credit Card', value: 'Credit' }, { label: 'Debit Card', value: 'Debit' }];
  cardBrandOptions = [{ label: 'Visa', value: 'Visa' }, { label: 'MasterCard', value: 'Mastercard' }];

  _libReady;     // Promise that resolves when script is loaded
  _mounted = false;
  cc;            // customcheckout instance

  connectedCallback() {
    // Load the script ONCE and keep a promise we can await later
    this._libReady = loadScript(this, BamboraCheckoutJS)
      .then(() => {
        console.log('typeof window.customcheckout ' + typeof window.customcheckout);
        if (typeof window.customcheckout !== 'function') {
          throw new Error('Bambora library loaded but window.customcheckout is not a function');
        }
      })
      .catch((e) => {
        this.errorMessage = 'Payment library failed to load.';
        throw e;
      });
  }

  async renderedCallback() {
    let cardNumber = this.template.querySelector('[data-id="card-number"]');
    console.log('cardNumber ' + cardNumber);
    
    this.mount(cardNumber);
  }

  handleAmountChange(e){ this.amount = e.target.value; }
  handleNameChange(e){ this.nameOnCard = e.target.value; }
  handleCardTypeChange(e){ this.cardType = e.detail.value; }
  handleCardBrandChange(e){ this.cardBrand = e.detail.value; }

  handlePay() {
    this.errorMessage = '';
    if (!this.amount || this.amount <= 0) { this.errorMessage = 'Amount must be greater than 0.'; return; }
    if (!this.nameOnCard) { this.errorMessage = 'Please enter the name on card.'; return; }
    if (!this.cc) { this.errorMessage = 'Payment client not ready.'; return; }

    this.cc.createToken((result) => {
      if (result?.error) {
        this.errorMessage = result.error.message || 'Invalid payment details. Please check your card info.';
      } else {
        chargePayment({
          token: result.token,
          amount: Number(this.amount),
          nameOnCard: this.nameOnCard,
          cardType: this.cardType,
          cardBrand: this.cardBrand
        })
        .then((res) => { if (!res?.success) this.errorMessage = res?.message || 'Payment failed.'; })
        .catch((err) => { this.errorMessage = (err?.body?.message || err?.message || 'Payment failed.'); });
      }
    });
  }
}
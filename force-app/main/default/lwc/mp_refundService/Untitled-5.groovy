
import { LightningElement, track } from 'lwc';
import initCheckout from '@salesforce/apex/MP_BamboraService.initCheckout';
import verifyPayment from '@salesforce/apex/MP_BamboraService.verifyPayment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class MpBamboraCheckoutPage extends LightningElement {
    // input-bound property
    @track feeId = '';
    @track checkoutUrl;
    @track isLoading = false;

    get isDisabled(){
        return (this.isLoading || !this.feeId);
    }

    // ───────────────────────── event handlers ──────────────────────────
    handleIdChange(event) {
        this.feeId = event.target.value.trim();
    }

    async handleSubmit() {
        if (!this.feeId) {
            this.toast('Missing Fee Id', 'Please enter a Fee Id first.', 'warning');
            return;
        }
        await this.loadCheckout();          // call Apex & set iframe
    }

    async loadCheckout() {
        this.isLoading = true;
        this.checkoutUrl = null;            // clear any previous iframe
        try {
            this.checkoutUrl = await initCheckout({ feeId: this.feeId });
        } catch (err) {
            this.toast('Checkout error', this.errorMsg(err), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    connectedCallback() {
        window.addEventListener('message', this.handleIframeMsg.bind(this));
    }

    // receive postMessage from approved / declined pages
    async handleIframeMsg(evt) {
        if (evt.origin !== window.origin) { return; }
        if (evt.data?.paymentComplete) {
            await this.confirmServerStatus();
        }
    }

    async confirmServerStatus() {
        try {
            const status = await verifyPayment({ feeId: this.feeId });
            if (status === 'Approved') {
                this.toast('Payment approved', 'Thank you!', 'success');
            } else {
                this.toast('Payment status', `Current status: ${status}`, 'info');
            }
        } catch (e) {
            this.toast('Verification failed', this.errorMsg(e), 'warning');
        }
    }

    // ───────────────────────── helpers ──────────────────────────
    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
    errorMsg(err) {
        return err?.body?.message || err.message || 'Unexpected error';
    }
}
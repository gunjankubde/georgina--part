import { LightningElement, api, track } from 'lwc';
import reversePayment from '@salesforce/apex/Mp_BamboraRefundService.reversePayment';

export default class Mp_refundService extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track isRefunded = false;
    @track hideButton = false;
    @track message = '';
    @track messageClass = '';

    handleRefund() {
        this.isLoading = true;
        reversePayment({ paymentReceiptId: this.recordId })
            .then(result => {
                this.isLoading = false;

                if (result && result.toLowerCase() === 'success') {
                    this.isRefunded = true;
                    this.hideButton = true;
                    this.message = 'The payment was refunded successfully.';
                    this.messageClass = 'slds-text-color_success slds-align--absolute-center slds-text-font_monospace';
                } else {
                    this.hideButton = true;
                    this.message = 'Failed to refund. Please try again.';
                    this.messageClass = 'slds-text-color_error slds-align--absolute-center slds-text-font_monospace';
                }
            })
            .catch(() => {
                this.isLoading = false;
                this.hideButton = true;
                this.message = 'Refund failed due to an unexpected error.';
                this.messageClass = 'slds-text-color_error slds-align--absolute-center slds-text-font_monospace';
            });
    }
}
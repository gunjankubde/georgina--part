import { LightningElement, api, track, wire } from 'lwc';
import initCheckout from '@salesforce/apex/MP_BamboraService.initCheckout';
import checkPaymentEligibility from '@salesforce/apex/MP_BamboraService.checkPaymentEligibility';
import initCheckoutWithFeeItems from '@salesforce/apex/MP_BamboraService.initCheckoutWithFeeItems';
import getFeeItems from '@salesforce/apex/MP_BamboraService.getFeeItems';
import getImageUrl from '@salesforce/apex/MP_BamboraService.getImageUrl';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import MP_Platform_PaymentNotEligibleMsg from "@salesforce/label/c.MP_Platform_PaymentNotEligibleMsg";
import MP_Community_PaymentNotEligibleMsg from "@salesforce/label/c.MP_Community_PaymentNotEligibleMsg";

export default class mP_BamboraCheckoutPage extends LightningElement {

    Label = {
        MP_Platform_PaymentNotEligibleMsg,
        MP_Community_PaymentNotEligibleMsg
    }

    @api recordId;
    @api selectedFeeItems;
    lstFeeItems;
    imageUrl;
    @track checkoutUrl;
    @track isLoading = false;
    @track paymentVerified = false;
    @api hidePayButton = false;
    showFeeItems = false;
    @api hideModal = false;
    isPaymentEligible = false;

    columns = [
        { label: 'Name', fieldName: 'Name', type: 'text' },
        { label: 'Amount', fieldName: 'FeeAmount', type: 'text' },
        { label: 'Tax Amount', fieldName: 'Tax_Amount__c', type: 'text' },
        { label: 'Total', fieldName: 'Total_Amount__c', type: 'text' }
    ];

    handleRowSelection(event) {
        try {
            this.selectedFeeItems = event.detail.selectedRows;
        } catch (err) {
            console.log('handleRowSelection ' + err);
        }
    }

    handleNextRowSelection() {

        if (this.selectedFeeItems == null || this.selectedFeeItems === undefined ||
            this.selectedFeeItems.length === 0) {
            this.toast('Error', 'No Selected items. Payment process cannot proceed', 'error');
            return;
        }

        this.showFeeItems = false;

        initCheckoutWithFeeItems({ strfeeItems: JSON.stringify(this.selectedFeeItems) })
            .then(result => {
                this.checkoutUrl = result;
            })
            .catch(err => {
                this.toast('Couldn’t start payment', this.errorMsg(err), 'error');
            })
    }

    handlePay() {
        this.hidePayButton = true;
        this.init();
    }

    closeModal() {
        this.hidePayButton = false;
        this.showFeeItems = false;
        this.checkoutUrl = null;
        this.selectedFeeItems = null;
        this.lstFeeItems = null;

        if (this.isPaymentEligible) {
            getFeeItems({ recordId: this.recordId })
                .then(result => {
                    this.lstFeeItems = result;
                    if (this.lstFeeItems == null || this.lstFeeItems === undefined ||
                        this.lstFeeItems.length === 0) {
                        this.toast('Error', 'No Fee Items to Pay', 'error');
                        this.showFeeItems = false;
                    } else {
                        this.showFeeItems = true;
                    }
                })
                .catch(error => {
                    console.log('error ' + JSON.stringify(error));
                })
        }

    }

    @wire(getImageUrl, { name: 'Georgina250125-05' })
    wiredImage({ data, error }) {
        if (data) {
            this.imageUrl = data;
        } else if (error) {
            console.error('Error fetching image URL:', error);
        }
    }

    async handleSubmit() {
        if (!this.recordId) {
            this.toast('Missing Fee Id', 'Please enter a Fee Id first.', 'warning');
            return;
        }
        await this.loadCheckout(); 
    }

    async connectedCallback() {
        if (this.hidePayButton) this.init();
    }

    async init() {
        if (this.recordId) {

            await checkPaymentEligibility({ recordId: this.recordId })
                .then(result => {
                    this.isPaymentEligible = result;

                    if (!this.isPaymentEligible) {
                        if (window.location.hostname.includes('.site.com')) { //checking if it is community page
                            this.toast('Payment Eligibility', this.Label.MP_Community_PaymentNotEligibleMsg, 'warning');
                        } else {
                            this.toast('Payment Eligibility', this.Label.MP_Platform_PaymentNotEligibleMsg, 'warning');
                        }
                    } else {
                        getFeeItems({ recordId: this.recordId })
                            .then(result1 => {
                                this.lstFeeItems = result1;
                                if (this.lstFeeItems == null || this.lstFeeItems === undefined ||
                                    this.lstFeeItems.length === 0) {
                                    this.toast('Error', 'No Fee Items to Pay', 'error');
                                    this.showFeeItems = false;
                                } else {
                                    this.showFeeItems = true;
                                }
                            })
                            .catch(error => {
                                console.log('error ' + JSON.stringify(error));
                            })
                    }
                })
                .catch(error => {
                    this.toast('Error checkPaymentEligibility', error[0].message, 'error');
                })

            if (this.isPaymentEligible) {
                getFeeItems({ recordId: this.recordId })
                    .then(result => {
                        this.lstFeeItems = result;
                        if (this.lstFeeItems == null || this.lstFeeItems === undefined ||
                            this.lstFeeItems.length === 0) {
                            this.toast('Error', 'No Fee Items to Pay', 'error');
                            this.showFeeItems = false;
                        } else {
                            this.showFeeItems = true;
                        }
                    })
                    .catch(error => {
                        console.log('error ' + JSON.stringify(error));
                    })
            }
        }
    }

    async loadCheckout() {
        this.checkoutUrl = null;
        try {
            this.checkoutUrl = await initCheckout({ recordId: this.recordId });
        } catch (err) {
            this.toast('Couldn’t start payment', this.errorMsg(err), 'error');
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
    errorMsg(err) {
        return err && err.body && err.body.message ? err.body.message : err.message;
    }

}
import { LightningElement, api } from 'lwc';

export default class MpTakePayment extends LightningElement {
  @api recordId;
  executeFlow = false;

  handlePay() {
    this.executeFlow = true;
  }

  get inputVariables() {
    return [
      {
        name: "recordId",
        type: "String",
        value: this.recordId,
      }
    ];
  }

  handleStatusChange(event) {
    if (event.detail.status === "FINISHED") {
      this.executeFlow = false;
    }
  }

  closeModal() {
    this.executeFlow = false;
  }
}
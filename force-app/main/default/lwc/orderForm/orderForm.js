import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import { saveOrder, getErrorMessage } from 'c/orderDataService';
import { createEmptyOrderDraft, ORDER_STATUS_OPTIONS } from 'c/orderModel';

export default class OrderForm extends LightningElement {
    draft = createEmptyOrderDraft();
    isSaving = false;
    statusOptions = ORDER_STATUS_OPTIONS;

    handleInputChange(event) {
        const field = event.target.dataset.field;
        this.draft = {
            ...this.draft,
            [field]: event.detail.value
        };
    }

    async handleSubmit() {
        if (!this.validateForm()) {
            return;
        }

        this.isSaving = true;
        try {
            const id = await saveOrder(this.draft);
            this.dispatchEvent(new CustomEvent('ordersaved', { detail: { id } }));
            this.draft = createEmptyOrderDraft();
        } catch (error) {
            this.showToast('Create order failed', getErrorMessage(error), 'error');
        } finally {
            this.isSaving = false;
        }
    }

    validateForm() {
        const inputs = Array.from(this.template.querySelectorAll('lightning-input, lightning-combobox'));
        return inputs.every((input) => {
            input.reportValidity();
            return input.checkValidity();
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}

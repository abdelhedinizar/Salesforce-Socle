import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import { fetchOrders, setOrderStatus, getErrorMessage } from 'c/orderDataService';

export default class OrderManager extends LightningElement {
    orders = [];
    isLoading = false;

    connectedCallback() {
        void this.loadOrders();
    }

    async handleOrderSaved() {
        await this.loadOrders();
        this.showToast('Success', 'Order created successfully.', 'success');
    }

    async handleStatusChange(event) {
        const { orderId, status } = event.detail;
        this.isLoading = true;

        try {
            await setOrderStatus(orderId, status);
            await this.loadOrders();
            this.showToast('Success', `Order moved to ${status}.`, 'success');
        } catch (error) {
            this.showToast('Status update failed', getErrorMessage(error), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    async loadOrders() {
        this.isLoading = true;
        try {
            this.orders = await fetchOrders();
        } catch (error) {
            this.showToast('Error loading orders', getErrorMessage(error), 'error');
        } finally {
            this.isLoading = false;
        }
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

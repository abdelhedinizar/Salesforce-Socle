import getOrders from '@salesforce/apex/OrderController.getOrders';
import createOrder from '@salesforce/apex/OrderController.createOrder';
import updateOrderStatus from '@salesforce/apex/OrderController.updateOrderStatus';

import { normalizeOrders, toCreateOrderPayload } from 'c/orderModel';

export async function fetchOrders() {
    const orders = await getOrders();
    return normalizeOrders(orders);
}

export async function saveOrder(orderDraft) {
    return createOrder({
        orderInput: toCreateOrderPayload(orderDraft)
    });
}

export async function setOrderStatus(orderId, status) {
    return updateOrderStatus({ orderId, newStatus: status });
}

export function getErrorMessage(error) {
    return error?.body?.message || error?.message || 'Unknown error';
}

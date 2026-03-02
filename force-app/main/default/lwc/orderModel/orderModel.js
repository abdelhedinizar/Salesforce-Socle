export const ORDER_STATUSES = Object.freeze(['Draft', 'Submitted', 'Processing', 'Shipped', 'Cancelled']);

export const ORDER_STATUS_OPTIONS = ORDER_STATUSES.map((status) => ({
    label: status,
    value: status
}));

export const ORDER_ROW_ACTIONS = Object.freeze([
    { label: 'Set to Submitted', name: 'Submitted' },
    { label: 'Set to Processing', name: 'Processing' },
    { label: 'Set to Shipped', name: 'Shipped' },
    { label: 'Set to Cancelled', name: 'Cancelled' }
]);

export const ORDER_TABLE_COLUMNS = Object.freeze([
    { label: 'Order #', fieldName: 'Name', type: 'text' },
    { label: 'Customer', fieldName: 'CustomerName__c', type: 'text' },
    { label: 'Order Date', fieldName: 'OrderDate__c', type: 'date' },
    { label: 'Total', fieldName: 'TotalAmount__c', type: 'currency' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    {
        type: 'action',
        typeAttributes: {
            rowActions: ORDER_ROW_ACTIONS,
            menuAlignment: 'right'
        }
    }
]);

export function createEmptyOrderDraft() {
    return {
        customerName: '',
        orderDate: '',
        totalAmount: null,
        status: 'Draft'
    };
}

export function toCreateOrderPayload(draft) {
    const normalizedAmount =
        draft?.totalAmount === null || draft?.totalAmount === undefined || draft?.totalAmount === ''
            ? null
            : Number(draft.totalAmount);

    return {
        customerName: draft?.customerName || '',
        orderDate: draft?.orderDate || null,
        totalAmount: normalizedAmount,
        status: draft?.status || 'Draft'
    };
}

export function normalizeOrders(orders) {
    return Array.isArray(orders) ? orders : [];
}

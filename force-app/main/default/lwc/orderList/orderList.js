import { LightningElement, api } from 'lwc';
import { ORDER_TABLE_COLUMNS } from 'c/orderModel';

export default class OrderList extends LightningElement {
    columns = ORDER_TABLE_COLUMNS;

    @api orders = [];
    @api isLoading = false;

    handleRowAction(event) {
        const status = event.detail.action.name;
        const orderId = event.detail.row.Id;

        this.dispatchEvent(
            new CustomEvent('statuschange', {
                detail: { orderId, status }
            })
        );
    }
}

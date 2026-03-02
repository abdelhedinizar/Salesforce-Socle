public with sharing class OrderController {
    public class OrderInput {
        @AuraEnabled public String customerName;
        @AuraEnabled public Date orderDate;
        @AuraEnabled public Decimal totalAmount;
        @AuraEnabled public String status;
    }

    @AuraEnabled(cacheable=true)
    public static List<Order__c> getOrders() {
        return OrderService.getOrders();
    }

    @AuraEnabled
    public static Id createOrder(OrderInput orderInput) {
        OrderService.CreateOrderRequest request = new OrderService.CreateOrderRequest();
        request.customerName = orderInput == null ? null : orderInput.customerName;
        request.orderDate = orderInput == null ? null : orderInput.orderDate;
        request.totalAmount = orderInput == null ? null : orderInput.totalAmount;
        request.status = orderInput == null ? null : orderInput.status;

        return OrderService.createOrder(request);
    }

    @AuraEnabled
    public static void updateOrderStatus(Id orderId, String newStatus) {
        OrderService.updateOrderStatus(orderId, newStatus);
    }
}

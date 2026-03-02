public inherited sharing class OrderService {
    public class CreateOrderRequest {
        public String customerName;
        public Date orderDate;
        public Decimal totalAmount;
        public String status;
    }

    private static final Set<String> ALLOWED_STATUSES = new Set<String>{
        'Draft', 'Submitted', 'Processing', 'Shipped', 'Cancelled'
    };

    public static List<Order__c> getOrders() {
        ensureObjectReadable();
        return OrderSelector.selectRecentOrders(200);
    }

    public static Id createOrder(CreateOrderRequest request) {
        validateCreateRequest(request);
        ensureObjectCreatable();

        Order__c rawOrder = new Order__c(
            CustomerName__c = request.customerName,
            OrderDate__c = request.orderDate,
            TotalAmount__c = request.totalAmount,
            Status__c = request.status
        );

        SObjectAccessDecision accessDecision = Security.stripInaccessible(
            AccessType.CREATABLE,
            new List<SObject>{ rawOrder }
        );
        Order__c safeOrder = (Order__c) accessDecision.getRecords()[0];

        Database.SaveResult result = Database.insert(safeOrder, AccessLevel.USER_MODE);
        if (!result.isSuccess()) {
            throw new AuraHandledException(result.getErrors()[0].getMessage());
        }

        return result.getId();
    }

    public static void updateOrderStatus(Id orderId, String newStatus) {
        if (orderId == null) {
            throw new AuraHandledException('Order Id is required.');
        }
        if (!isValidStatus(newStatus)) {
            throw new AuraHandledException('Invalid order status.');
        }

        ensureObjectReadable();
        ensureObjectUpdatable();

        Order__c currentOrder = OrderSelector.selectForStatusUpdate(orderId);
        if (currentOrder == null) {
            throw new AuraHandledException('Order not found or inaccessible.');
        }

        if (!isValidTransition(currentOrder.Status__c, newStatus)) {
            throw new AuraHandledException(
                'Invalid status transition from ' + currentOrder.Status__c + ' to ' + newStatus + '.'
            );
        }

        Order__c orderToUpdate = new Order__c(
            Id = orderId,
            Status__c = newStatus
        );

        SObjectAccessDecision accessDecision = Security.stripInaccessible(
            AccessType.UPDATABLE,
            new List<SObject>{ orderToUpdate }
        );
        Order__c safeOrder = (Order__c) accessDecision.getRecords()[0];

        Database.SaveResult result = Database.update(safeOrder, AccessLevel.USER_MODE);
        if (!result.isSuccess()) {
            throw new AuraHandledException(result.getErrors()[0].getMessage());
        }
    }

    @TestVisible
    static Boolean isValidTransition(String currentStatus, String nextStatus) {
        if (!isValidStatus(currentStatus) || !isValidStatus(nextStatus)) {
            return false;
        }

        if (currentStatus == nextStatus) {
            return true;
        }

        if (currentStatus == 'Cancelled' || currentStatus == 'Shipped') {
            return false;
        }

        if (nextStatus == 'Draft') {
            return false;
        }

        return true;
    }

    private static void validateCreateRequest(CreateOrderRequest request) {
        if (request == null) {
            throw new AuraHandledException('Order payload is required.');
        }
        if (String.isBlank(request.customerName)) {
            throw new AuraHandledException('Customer name is required.');
        }
        if (request.orderDate == null) {
            throw new AuraHandledException('Order date is required.');
        }
        if (request.totalAmount == null || request.totalAmount < 0) {
            throw new AuraHandledException('Total amount must be zero or greater.');
        }
        if (!isValidStatus(request.status)) {
            throw new AuraHandledException('A valid status is required.');
        }
    }

    private static Boolean isValidStatus(String status) {
        return !String.isBlank(status) && ALLOWED_STATUSES.contains(status);
    }

    private static void ensureObjectReadable() {
        if (!Schema.sObjectType.Order__c.isAccessible()) {
            throw new AuraHandledException('You do not have access to Order records.');
        }
    }

    private static void ensureObjectCreatable() {
        if (!Schema.sObjectType.Order__c.isCreateable()) {
            throw new AuraHandledException('You do not have permission to create orders.');
        }
    }

    private static void ensureObjectUpdatable() {
        if (!Schema.sObjectType.Order__c.isUpdateable()) {
            throw new AuraHandledException('You do not have permission to update orders.');
        }
    }
}

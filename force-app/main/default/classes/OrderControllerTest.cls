@IsTest
private class OrderControllerTest {
    @IsTest
    static void createAndFetchOrders() {
        Test.startTest();
        OrderController.OrderInput input = new OrderController.OrderInput();
        input.customerName = 'Acme Inc';
        input.orderDate = Date.today();
        input.totalAmount = 149.99;
        input.status = 'Draft';

        Id createdOrderId = OrderController.createOrder(input);
        List<Order__c> fetchedOrders = OrderController.getOrders();
        Test.stopTest();

        System.assertNotEquals(null, createdOrderId, 'Order should be created.');
        System.assert(fetchedOrders.size() > 0, 'At least one order should be returned.');
    }

    @IsTest
    static void updateOrderStatusSuccessfully() {
        Order__c seedOrder = new Order__c(
            CustomerName__c = 'Globex',
            OrderDate__c = Date.today(),
            TotalAmount__c = 50,
            Status__c = 'Draft'
        );
        insert seedOrder;

        Test.startTest();
        OrderController.updateOrderStatus(seedOrder.Id, 'Processing');
        Test.stopTest();

        Order__c updated = [SELECT Status__c FROM Order__c WHERE Id = :seedOrder.Id LIMIT 1];
        System.assertEquals('Processing', updated.Status__c, 'Status should be updated.');
    }

    @IsTest
    static void rejectInvalidStatusTransition() {
        Order__c seedOrder = new Order__c(
            CustomerName__c = 'Soylent',
            OrderDate__c = Date.today(),
            TotalAmount__c = 88,
            Status__c = 'Cancelled'
        );
        insert seedOrder;

        Test.startTest();
        try {
            OrderController.updateOrderStatus(seedOrder.Id, 'Processing');
            System.assert(false, 'Expected exception for invalid transition.');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage().contains('Invalid status transition'));
        }
        Test.stopTest();
    }
}

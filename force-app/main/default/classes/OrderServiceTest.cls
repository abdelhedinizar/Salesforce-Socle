@IsTest
private class OrderServiceTest {
    @IsTest
    static void transitionRulesAreApplied() {
        System.assertEquals(true, OrderService.isValidTransition('Draft', 'Submitted'));
        System.assertEquals(false, OrderService.isValidTransition('Shipped', 'Processing'));
        System.assertEquals(false, OrderService.isValidTransition('Cancelled', 'Submitted'));
        System.assertEquals(false, OrderService.isValidTransition('Draft', 'DraftX'));
    }

    @IsTest
    static void createOrderValidatesPayload() {
        Test.startTest();
        try {
            OrderService.createOrder(null);
            System.assert(false, 'Expected validation exception.');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage().contains('Order payload is required'));
        }
        Test.stopTest();
    }
}

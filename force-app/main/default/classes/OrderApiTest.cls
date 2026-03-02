@IsTest
private class OrderApiTest {
    @IsTest
    static void getOrdersReturns200() {
        insert new Order__c(
            CustomerName__c = 'API Customer',
            OrderDate__c = Date.today(),
            TotalAmount__c = 120,
            Status__c = 'Draft'
        );

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/v1/orders';
        req.httpMethod = 'GET';
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        OrderApi.getOrders();
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('API Customer'));
    }

    @IsTest
    static void createOrderReturns201() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/v1/orders';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(
            '{"customerName":"REST Buyer","orderDate":"' + String.valueOf(Date.today()) + '","totalAmount":55,"status":"Draft"}'
        );

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        OrderApi.createOrder();
        Test.stopTest();

        System.assertEquals(201, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('id'));
    }
}

@RestResource(urlMapping='/v1/orders/*')
global with sharing class OrderApi {
    global class OrderApiRequest {
        public String customerName;
        public Date orderDate;
        public Decimal totalAmount;
        public String status;
    }

    global class StatusUpdateRequest {
        public Id orderId;
        public String status;
    }

    @HttpGet
    global static void getOrders() {
        RestResponse response = RestContext.response;
        try {
            response.statusCode = 200;
            response.addHeader('Content-Type', 'application/json');
            response.responseBody = Blob.valueOf(JSON.serialize(OrderService.getOrders()));
        } catch (Exception ex) {
            writeError(500, ex.getMessage());
        }
    }

    @HttpPost
    global static void createOrder() {
        RestResponse response = RestContext.response;
        try {
            OrderApiRequest requestBody = (OrderApiRequest) JSON.deserialize(
                RestContext.request.requestBody.toString(),
                OrderApiRequest.class
            );

            OrderService.CreateOrderRequest serviceRequest = new OrderService.CreateOrderRequest();
            serviceRequest.customerName = requestBody.customerName;
            serviceRequest.orderDate = requestBody.orderDate;
            serviceRequest.totalAmount = requestBody.totalAmount;
            serviceRequest.status = requestBody.status;

            Id orderId = OrderService.createOrder(serviceRequest);
            response.statusCode = 201;
            response.addHeader('Content-Type', 'application/json');
            response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{ 'id' => orderId }));
        } catch (Exception ex) {
            writeError(400, ex.getMessage());
        }
    }

    @HttpPatch
    global static void patchOrderStatus() {
        RestResponse response = RestContext.response;
        try {
            StatusUpdateRequest requestBody = (StatusUpdateRequest) JSON.deserialize(
                RestContext.request.requestBody.toString(),
                StatusUpdateRequest.class
            );

            OrderService.updateOrderStatus(requestBody.orderId, requestBody.status);
            response.statusCode = 204;
        } catch (Exception ex) {
            writeError(400, ex.getMessage());
        }
    }

    private static void writeError(Integer statusCode, String message) {
        RestResponse response = RestContext.response;
        response.statusCode = statusCode;
        response.addHeader('Content-Type', 'application/json');
        response.responseBody = Blob.valueOf(
            JSON.serialize(new Map<String, Object>{
                'error' => message
            })
        );
    }
}

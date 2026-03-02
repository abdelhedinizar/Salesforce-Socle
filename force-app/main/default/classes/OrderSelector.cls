public inherited sharing class OrderSelector {
    public static List<Order__c> selectRecentOrders(Integer recordLimit) {
        Integer safeLimit = (recordLimit == null || recordLimit <= 0 || recordLimit > 200)
            ? 200
            : recordLimit;

        return [
            SELECT Id, Name, CustomerName__c, OrderDate__c, TotalAmount__c, Status__c, LastModifiedDate
            FROM Order__c
            WITH USER_MODE
            ORDER BY LastModifiedDate DESC
            LIMIT :safeLimit
        ];
    }

    public static Order__c selectForStatusUpdate(Id orderId) {
        List<Order__c> rows = [
            SELECT Id, Status__c
            FROM Order__c
            WHERE Id = :orderId
            WITH USER_MODE
            LIMIT 1
        ];

        return rows.isEmpty() ? null : rows[0];
    }
}

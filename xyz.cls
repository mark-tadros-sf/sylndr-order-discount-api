@RestResource(urlMapping='/XYZOrderAPI/*')
global with sharing class xyz {
    global class OrderRequest {
        public String customerEmail;
        public List<Item> items;
    }
    global class Item {
        public String itemType; // 'Device' or 'Service'
        public Decimal price;
        public Integer quantity;
    }
    @HttpPost
    global static String processOrder() {
        RestRequest req = RestContext.request;
        String jsonBody = req.requestBody.toString();
        
        OrderRequest order = (OrderRequest) JSON.deserialize(jsonBody, OrderRequest.class);
        
        Decimal totalDevices = 0;
        Decimal totalServices = 0;
        
        // حساب إجمالي كل نوع لوحده
        for(Item i : order.items) {
            Decimal lineTotal = i.price * i.quantity;
            if(i.itemType == 'Device') {
                totalDevices += lineTotal;
            } else if(i.itemType == 'Service') {
                totalServices += lineTotal;
            }
        }
        
        // تطبيق شرائح خصم الأجهزة (Devices)
        Decimal deviceDiscountRate = 0;
        if(totalDevices >= 30000) {
            deviceDiscountRate = 0.10;
        } else if(totalDevices >= 10000) {
            deviceDiscountRate = 0.07;
        } else if(totalDevices > 0) {
            deviceDiscountRate = 0.05;
        }
        
        // تطبيق شرائح خصم الخدمات (Services)
        Decimal serviceDiscountRate = 0;
        if(totalServices >= 30000) {
            serviceDiscountRate = 0.15;
        } else if(totalServices >= 10000) {
            serviceDiscountRate = 0.10;
        } else if(totalServices > 0) {
            serviceDiscountRate = 0.07;
        }
        
        Decimal finalDeviceTotal = totalDevices - (totalDevices * deviceDiscountRate);
        Decimal finalServiceTotal = totalServices - (totalServices * serviceDiscountRate);
        Decimal grandTotal = finalDeviceTotal + finalServiceTotal;
        
        return 'Order processed successfully. Grand Total after discount: ' + grandTotal;
    }
}

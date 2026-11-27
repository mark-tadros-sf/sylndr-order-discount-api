# Order Discount REST API - Salesforce Apex REST Integration

An inbound REST integration built on the Salesforce platform. A single Apex REST endpoint receives an order as JSON (customer email plus line items of type Device or Service), applies tiered discounts per item type, and returns the discounted grand total.

## Endpoint

- **Method:** POST
- **URL mapping:** `/services/apexrest/XYZOrderAPI/*`
- **Request body:**

```json
{
  "customerEmail": "customer@example.com",
  "items": [
    { "itemType": "Device", "price": 15000, "quantity": 2 },
    { "itemType": "Service", "price": 5000, "quantity": 1 }
  ]
}
```

- **Response:** `Order processed successfully. Grand Total after discount: <total>`

## Discount tiers

| Item type | Total amount | Discount |
| --- | --- | --- |
| Device | any amount above 0 | 5% |
| Device | >= 10,000 | 7% |
| Device | >= 30,000 | 10% |
| Service | any amount above 0 | 7% |
| Service | >= 10,000 | 10% |
| Service | >= 30,000 | 15% |

## Implementation

- `classes/xyz.cls` - the `@RestResource` class. Deserializes the request into typed inner classes (`OrderRequest`, `Item`), totals each item type, applies the tier for each type, and returns the grand total. Code comments are in Egyptian Arabic.
- `XYZOrderControllerTest` - dedicated test class (the org reports 80% coverage for this code).
- Pure inbound endpoint: no outbound callouts, no named credentials, no remote site settings.

## Supporting data model

| Object | Key fields | Relationships |
| --- | --- | --- |
| Sales_Quote__c | Device Discount Percentage, Final Device Discount Amount, Total Devices Amount, Total Services Amount, Expiry Date, Status | Master-Detail to Account |
| Service_Contract__c | Assigned Delivery Team, Status | Master-Detail to Account |

## Automation

- `Account Segmentation and Priority Flow` (autolaunched): segments accounts and sets priority.
- `Service Contract Delivery Assignment Flow` (autolaunched): assigns the delivery team on service contracts.

## Screenshots

### Apex classes (endpoint + test class)
![Apex classes](01-apex-classes.png)

### Sales Quote object
![Sales Quote fields](02-sales-quote-fields.png)

### Service Contract object
![Service Contract fields](03-service-contract-fields.png)

### Flows
![Flows](04-flows-list.png)

## Demo video

[Watch the demo video](demo.mp4): a walkthrough covering this org (XYZ Sales Management, Accounts and Sales Quotes) and the endpoint contract, plus the companion aurora-motors-appointment-booking app.

## Built with

Apex REST (`@RestResource`, `@HttpPost`), JSON deserialization, custom objects with master-detail relationships, Salesforce Flow.

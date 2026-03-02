# Salesforce Order Management Starter

This project is a clean Salesforce DX baseline for learning and applying best practices in:

- LWC component architecture
- Apex service/controller patterns
- Platform API and security patterns (CRUD/FLS, `with sharing`, user-mode data operations)

## What is included

- `Order__c` custom object + fields for order management.
- `OrderController` Apex class with:
  - thin LWC-facing entry points
- `OrderService` Apex class with:
  - business rules and validation
  - CRUD/FLS checks
  - `Security.stripInaccessible` for field-level safety
- `OrderSelector` Apex class with:
  - centralized SOQL (`WITH USER_MODE`)
- `OrderApi` REST class with:
  - `GET /services/apexrest/v1/orders`
  - `POST /services/apexrest/v1/orders`
  - `PATCH /services/apexrest/v1/orders`
- `OrderControllerTest` Apex tests.
- Modular LWC:
  - `orderManager` (container/orchestration)
  - `orderForm` (create order)
  - `orderList` (display and update status)
  - `orderDataService` (Apex call wrappers + error mapping)
  - `orderModel` (shared UI constants + payload mapping)
- `Order_Management` permission set.

## Suggested next steps

1. Install Salesforce CLI (`sf`) and authenticate to a Dev Hub.
2. Create a scratch org:
   - `sf org create scratch -f config/project-scratch-def.json -a order-dev -d`
3. Push source:
   - `sf project deploy start -d force-app`
4. Assign permissions:
   - `sf org assign permset -n Order_Management -o order-dev`
5. Open org:
   - `sf org open -o order-dev`

## Architecture notes

- Keep LWC UI logic thin; centralize business rules in Apex/service layer.
- Always enforce CRUD/FLS in Apex exposed to UI or APIs.
- Prefer small, focused LWC components with clear input/output events.
- Add dedicated tests for positive + negative/security paths.

## Layered structure

- UI layer (LWC components): `orderManager`, `orderForm`, `orderList`
- Service layer (LWC JS modules): `orderDataService`, `orderModel`
- Server layer (Apex): `OrderController` -> `OrderService` -> `OrderSelector`
- API layer (Apex REST): `OrderApi` (reuses `OrderService`)

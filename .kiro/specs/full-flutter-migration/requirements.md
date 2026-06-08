# Requirements Document

## Introduction

This document specifies the requirements for migrating all remaining native Android Java modules of the irasasales app to Flutter. The existing Flutter project has Login, Dashboard, Sales Order Entry, Rekap Sales Order, Rekap Nota, and Rinci Nota already implemented. This migration covers the remaining ~80% of features: attendance tracking, product sampling, marketing samples, payment processing, billing/invoicing, customer registration (PKB), gift/reward management, competitor tracking, rider cost tracking, visit scheduling, sales targets, reporting, calculator, barcode scanning, stock loading, average purchase history, route time tracking, full synchronization, settings, APK updates, and all supporting infrastructure (Bluetooth printing, GPS tracking, network monitoring, root detection, encryption, and crash reporting).

## Glossary

- **App**: The irasasales Flutter mobile application for sales representatives
- **Sales_Rep**: The salesperson using the App in the field
- **Customer**: A retail outlet or shop visited by the Sales_Rep
- **Attendance_Module**: The module responsible for recording sales representative check-in/check-out times and locations
- **Sample_Module**: The module managing product samples distributed to customers
- **Marketing_Sample_Module**: The module handling marketing department sample requests and approvals
- **Payment_Module**: The module processing customer payments against invoices
- **Billing_Module**: The module managing outstanding customer invoices (tagihan)
- **PKB_Module**: The module for customer registration forms (Permohonan Kartu Berlangganan)
- **Gift_Module**: The module tracking gift/reward distribution to customers
- **Competitor_Module**: The module recording competitor product data observed in the field
- **Rider_Cost_Module**: The module tracking daily vehicle/delivery operational costs
- **Visit_Module**: The module managing daily customer visit schedules and tracking
- **Target_Module**: The module displaying sales targets at global, category, and product levels
- **Report_Module**: The module generating points and sales order reports
- **Calculator_Module**: The module providing pre-order estimation calculations
- **Scanner_Module**: The module providing barcode scanning via device camera
- **Stock_Loading_Module**: The module handling stock loading requests (Minta Muat)
- **Average_Purchase_Module**: The module displaying average customer purchase history (Rata Ambil)
- **Route_Time_Module**: The module tracking time spent on delivery routes (Waktu Keliling)
- **Sync_Module**: The module orchestrating full bidirectional data synchronization with the server
- **Settings_Module**: The module managing application configuration preferences
- **Update_Module**: The module handling in-app APK version updates
- **Print_Service**: The Bluetooth thermal printer communication service
- **Location_Service**: The GPS-based location tracking and geocoding service
- **Network_Monitor**: The service monitoring device network connectivity state
- **Root_Detector**: The utility detecting rooted/compromised devices
- **Encryption_Service**: The AES encryption utility for sensitive data
- **Crash_Reporter**: The Firebase Crashlytics integration for error reporting
- **DatabaseHelper**: The local SQLite database access layer using sqflite
- **ApiProvider**: The HTTP client layer using Dio for server communication
- **GetX**: The state management, routing, and dependency injection framework

## Requirements

### Requirement 1: Attendance Tracking

**User Story:** As a Sales_Rep, I want to record my daily attendance with location proof, so that my supervisor can verify my working hours and whereabouts.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Attendance_Module, THE App SHALL display the current date (in yyyy-MM-dd format), time (in HH:mm:ss format), and GPS coordinates (latitude and longitude to 6 decimal places) within 5 seconds of module load
2. WHEN the Sales_Rep submits an attendance record, THE Attendance_Module SHALL store the record locally in DatabaseHelper with timestamp, GPS coordinates (latitude and longitude), and device mock-location status, and confirm storage by displaying a success indicator within 2 seconds
3. WHEN the Sales_Rep submits an attendance record, THE Location_Service SHALL capture latitude, longitude, altitude, speed, accuracy (in meters), and mock-location flag, with a GPS acquisition timeout of 30 seconds
4. IF the Location_Service fails to obtain GPS coordinates within 30 seconds, THEN THE Attendance_Module SHALL display an error message indicating that location could not be determined, prevent submission of the attendance record, and retain any user-entered data on screen
5. WHEN network connectivity is available, THE Sync_Module SHALL upload pending attendance records to the server via ApiProvider within 30 seconds per request, marking each record with statusSync '1' upon successful server acknowledgment
6. IF the Sync_Module fails to upload an attendance record due to network error or server timeout, THEN THE Sync_Module SHALL retain the record locally with statusSync '0' and reattempt upload on the next connectivity availability check without discarding the record

### Requirement 2: Product Sampling

**User Story:** As a Sales_Rep, I want to record product samples given to customers, so that sample distribution is tracked and reported.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a new sample entry, THE Sample_Module SHALL display a customer selection list and a product selection list populated from the local database, allowing the Sales_Rep to select exactly one customer and one or more products per entry
2. WHEN the Sales_Rep adds a product to a sample entry, THE Sample_Module SHALL capture the product code, quantity in dus (0 to 9999), quantity in pcs (0 to 9999), expiry date in date format, and production code as a text field (maximum 50 characters)
3. IF the Sales_Rep attempts to save a sample entry with no customer selected or no products added, THEN THE Sample_Module SHALL prevent saving and display an error message indicating the missing required fields
4. WHEN the Sales_Rep saves a valid sample entry, THE Sample_Module SHALL store the record in DatabaseHelper with an auto-generated sample nota number following the pattern of a date-based prefix and a two-digit sequential suffix
5. WHEN the Sales_Rep opens the sample recap, THE Sample_Module SHALL display all sample entries for the current date grouped by customer, showing nota number, customer name, and total number of product lines per entry
6. WHEN network connectivity is available, THE Sync_Module SHALL upload all sample records with sync status unconfirmed to the server via ApiProvider
7. WHEN the server returns a successful confirmation for a sample submission, THE Sample_Module SHALL update the local sync status of that record from unconfirmed to confirmed
8. IF the server returns an error or the upload times out after 30 seconds, THEN THE Sync_Module SHALL retain the sample record in unconfirmed status for retry on the next sync attempt

### Requirement 3: Marketing Sample Management

**User Story:** As a Sales_Rep, I want to submit marketing sample requests and track their approval status, so that marketing promotions are fulfilled properly.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a marketing sample request, THE Marketing_Sample_Module SHALL allow selection of customer, products, and requested quantities in dus and pcs from the local database
2. WHEN the Sales_Rep submits a marketing sample request, THE Marketing_Sample_Module SHALL store the request locally in DatabaseHelper with pending status, timestamp, and Sales_Rep identifier
3. WHEN the Sales_Rep opens the marketing sample recap, THE Marketing_Sample_Module SHALL display all requests for the current date with their current approval status (pending, approved, or rejected)
4. WHEN a marketing sample request status is updated by the server during synchronization, THE Marketing_Sample_Module SHALL update the local record status to the server-provided value (approved or rejected)
5. WHEN the Sales_Rep opens the marketing sample submenu, THE Marketing_Sample_Module SHALL provide navigation to create new requests, view recap, and view approved requests
6. IF the Sales_Rep attempts to submit a marketing sample request without selecting at least one product with a quantity greater than zero, THEN THE Marketing_Sample_Module SHALL prevent submission and display an error message indicating the missing fields
7. WHEN network connectivity is available, THE Sync_Module SHALL upload pending marketing sample requests to the server via ApiProvider

### Requirement 4: Payment Processing

**User Story:** As a Sales_Rep, I want to record customer payments collected in the field, so that accounts receivable is updated accurately.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a payment record, THE Payment_Module SHALL display the list of customers from the local database and allow the Sales_Rep to select one paying customer
2. WHEN the Sales_Rep enters payment details, THE Payment_Module SHALL capture payment amount (integer, minimum 1), payment method (Tunai, EDC, Transfer, or QRIS), bank account reference, and proof-of-payment reference
3. WHEN the payment method is EDC, THE Payment_Module SHALL require selection of a customer bank name from the available bank list and a proof-of-payment reference of at least 10 characters
4. WHEN the Sales_Rep saves a payment record, THE Payment_Module SHALL store the record in the tb_bayar_tagihan table via DatabaseHelper with sync status set to pending
5. IF the entered payment amount does not equal the outstanding balance for the selected invoice, THEN THE Payment_Module SHALL display an error message indicating the mismatch and prevent saving
6. WHEN the Sales_Rep views a saved payment record, THE Payment_Module SHALL display all payment details including customer name, payment date, amount, payment method, and bank reference if applicable
7. WHILE network connectivity is available, THE Sync_Module SHALL upload pending payment records (statSync = '0') to the server via ApiProvider and update statSync to '1' upon successful server confirmation
8. IF the server upload fails or returns an unsuccessful response, THEN THE Sync_Module SHALL retain the payment record locally with statSync unchanged and display an error message indicating the sync failure
9. WHEN the Sales_Rep records a payment, THE Payment_Module SHALL automatically capture the current device timestamp (formatted as yyyy-MM-dd for date, datetime for waktu) and the vehicle number (nokend) associated with the current session

### Requirement 5: Billing and Invoicing

**User Story:** As a Sales_Rep, I want to view and manage outstanding customer invoices, so that I can collect payments efficiently during visits.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Billing_Module, THE App SHALL display a list of invoices with outstanding balance greater than zero for customers assigned to the Sales_Rep's current kelilingan route, sorted by customer name
2. WHEN the Sales_Rep selects an invoice, THE Billing_Module SHALL display invoice details including nota number, invoice date, customer name, original invoice amount, amount already paid, and remaining outstanding balance
3. WHEN the Sales_Rep opens the billing recap, THE Billing_Module SHALL display summary totals grouped by customer and payment status (unpaid, partially paid)
4. WHEN the Sales_Rep initiates payment against an invoice, THE Billing_Module SHALL navigate to the Payment_Module with the customer, nota number, invoice date, and outstanding balance amount pre-filled
5. WHEN invoice data is synchronized from the server, THE Billing_Module SHALL replace all local invoice records in DatabaseHelper with the server-provided dataset to reflect current outstanding balances
6. IF no outstanding invoices exist for the current route, THEN THE Billing_Module SHALL display an empty-state message indicating no pending invoices are available

### Requirement 6: Customer Registration (PKB)

**User Story:** As a Sales_Rep, I want to register new customers using the PKB form, so that new retail outlets are added to the system.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a new PKB form, THE PKB_Module SHALL capture the following fields: customer name (maximum 30 characters), shop name (maximum 30 characters), KTP/NIK, NPWP, business address (maximum 50 characters), home address (maximum 50 characters) with RT, RW, kelurahan, kecamatan, kab/kota, phone number 1, phone number 2, payment method preference (cara bayar), and GPS coordinates
2. WHEN the Sales_Rep saves a PKB form, THE PKB_Module SHALL validate that the following mandatory fields are non-empty: date, customer name, shop name, at least one of KTP or phone number 1, business address, daerah (matching an entry in the predefined daerah list), and payment method preference; and SHALL reject the save with a field-specific error indication if any mandatory field is missing or invalid
3. IF a phone number field contains special symbol characters, THEN THE PKB_Module SHALL reject the save and display an error indication that phone numbers must not contain symbols
4. WHEN the Sales_Rep saves a valid PKB form, THE PKB_Module SHALL generate a unique PKB number using the format PKB + 2-digit year + 2-digit month + 4-digit sequential number + kelilingan code + kota code, generate a unique customer ID, store the record in the tb_pkb table via DatabaseHelper with sync status set to "0" (not synced), and display the generated PKB number on screen
5. WHEN the Sales_Rep opens the PKB recap, THE PKB_Module SHALL display all submitted PKB forms and indicate each record's sync status as either "not synced" (status "0") or "synced" (status "1")
6. WHEN the Sales_Rep views a PKB form in full-screen mode, THE PKB_Module SHALL display all captured customer registration details including customer name, shop name, KTP/NIK, NPWP, business address, home address with sub-fields, phone numbers, payment method, GPS coordinates, and associated photos
7. WHEN network connectivity is available, THE Sync_Module SHALL upload pending PKB records (sync status "0") to the server via ApiProvider and update the sync status to "1" upon successful server response
8. WHEN the Sales_Rep saves a PKB form, THE Location_Service SHALL capture the current GPS coordinates and attach them to the record; IF GPS coordinates are unavailable, THEN THE Location_Service SHALL store an empty coordinate value and allow the form to be saved
9. IF the server upload of a PKB record fails due to network error or server error, THEN THE Sync_Module SHALL retain the record with sync status "0" and reattempt upload on the next sync cycle when connectivity is available

### Requirement 7: Gift and Reward Management

**User Story:** As a Sales_Rep, I want to record gifts and rewards distributed to customers, so that promotional programs are tracked.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a gift record, THE Gift_Module SHALL allow selection of customer from the local database and gift items with quantities (integer, minimum 1)
2. WHEN the Sales_Rep saves a gift record, THE Gift_Module SHALL store the record locally in DatabaseHelper with timestamp, Sales_Rep identifier, and sync status set to pending
3. IF the Sales_Rep attempts to save a gift record without selecting a customer or without adding at least one gift item with quantity greater than zero, THEN THE Gift_Module SHALL prevent saving and display an error message indicating the missing required fields
4. WHEN the Sales_Rep opens the gift recap, THE Gift_Module SHALL display all gift distributions for the current date grouped by customer, showing customer name, number of gift items, and sync status
5. WHEN the Sales_Rep views a gift record in full-screen mode, THE Gift_Module SHALL display complete gift distribution details including customer name, date, each gift item with quantity, and Sales_Rep name
6. WHEN network connectivity is available, THE Sync_Module SHALL upload pending gift records to the server via ApiProvider and update sync status upon successful confirmation

### Requirement 8: Competitor Data Tracking

**User Story:** As a Sales_Rep, I want to record competitor product observations during customer visits, so that the company has market intelligence data.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a competitor entry, THE Competitor_Module SHALL allow selection of a customer from the local database and input of competitor product name (maximum 100 characters), price (integer, 0 to 999,999,999), and observed quantity (integer, 0 to 99,999) at the customer location
2. WHEN the Sales_Rep saves a competitor entry, THE Competitor_Module SHALL store the record locally in DatabaseHelper with customer reference, date, Sales_Rep identifier, and a sync status of pending
3. WHEN the Sales_Rep opens the competitor recap, THE Competitor_Module SHALL display all competitor observations for the current date, showing customer name, competitor product name, price, and quantity for each entry
4. WHEN the Sales_Rep views a competitor record in full-screen mode, THE Competitor_Module SHALL display customer name, competitor product name, price, observed quantity, observation date, and Sales_Rep identifier
5. WHEN network connectivity is available, THE Sync_Module SHALL upload pending competitor records to the server via ApiProvider
6. IF the Sales_Rep attempts to save a competitor entry with competitor product name empty or price not provided, THEN THE Competitor_Module SHALL display an error message indicating the missing required fields and prevent saving

### Requirement 9: Rider Cost Tracking

**User Story:** As a Sales_Rep, I want to record daily vehicle and delivery operational costs, so that expenses are documented and reimbursable.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a rider cost entry, THE Rider_Cost_Module SHALL allow input of cost type (BBM, PARKIR, TIMBANGAN, UANG MAKAN, MAINTENANCE, LAINNYA), amount as a whole number between 1 and 999,999,999, payment method (TUNAI or FLASH), and optional notes up to 200 characters
2. IF the Sales_Rep attempts to add a cost item without selecting a cost type or entering an amount greater than zero, THEN THE Rider_Cost_Module SHALL reject the addition and display an error message indicating the missing required fields
3. WHEN the Sales_Rep adds multiple cost items, THE Rider_Cost_Module SHALL calculate and display the running total as the sum of all item amounts
4. WHEN the Sales_Rep saves a rider cost entry, THE Rider_Cost_Module SHALL store the header in tb_biaya_rider and detail items in tb_biaya_rider_rinci via DatabaseHelper
5. WHEN the Sales_Rep locks a rider cost entry, THE Rider_Cost_Module SHALL record the lock timestamp in the kunci_at field and prevent further additions, edits, or deletions of cost items
6. IF the Sales_Rep attempts to modify a locked rider cost entry, THEN THE Rider_Cost_Module SHALL reject the modification and display an error message indicating the entry is locked
7. WHEN the Sales_Rep views a rider cost entry in full-screen mode, THE Rider_Cost_Module SHALL display all cost line items including cost type, amount, payment method, notes, and the calculated total
8. WHEN network connectivity is available, THE Sync_Module SHALL upload pending rider cost records to the server via ApiProvider

### Requirement 10: Visit Scheduling and Tracking

**User Story:** As a Sales_Rep, I want to manage my daily customer visit schedule and record visit changes, so that route adherence is monitored.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Visit_Module, THE App SHALL display the list of scheduled customer visits for the current date, showing at minimum the customer identifier (idcust), customer name, and scheduled status (isjadwal), retrieved from local database records associated with the Sales_Rep's active kelilingan route code and selected vehicle (nokend)
2. WHEN the Sales_Rep modifies a visit schedule, THE Visit_Module SHALL store the change as a new record in tb_ubahkunjung containing the current date (tanggal), vehicle number (nokend), visit reference number (nopkh), reason text (keterangan), sales identifier (sales), and set statsync to '0' to mark it as pending synchronization
3. IF the Sales_Rep submits a visit modification without providing a reason (keterangan), THEN THE Visit_Module SHALL prevent the save and display an error message indicating that a reason is required
4. WHEN the Sales_Rep records visit detail changes, THE Visit_Module SHALL store one record per product in tb_ubahkunjung_detail containing: tanggal, nopkh, idcust, nonota, idprod, quantity fields (isipeti, isisatu, turunpeti, turunsatu, bayarpeti, bayarsatu), monetary values (nominal, bayarnominal), type (jenis), schedule flag (isjadwal), sales identifier, and statsync set to '0'
5. WHEN the Sales_Rep completes a visit modification, THE Visit_Module SHALL record the current device timestamp in the cetakjam field of the corresponding tb_ubahkunjung record in ISO 8601 format (yyyy-MM-dd HH:mm:ss) for receipt generation
6. WHEN network connectivity is available and tb_ubahkunjung contains records with statsync equal to '0', THE Sync_Module SHALL upload the pending visit modification records along with their associated tb_ubahkunjung_detail records to the server via ApiProvider, and upon a successful server response, update statsync to '1' for all synchronized records

### Requirement 11: Sales Target Management

**User Story:** As a Sales_Rep, I want to view my sales targets at global, category, and product levels, so that I can track progress toward goals.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Target_Module, THE App SHALL display overall sales target achievement as a summary showing target, actual, and achievement percentage for each metric (poin, 2in1, 3in1, OA, EC, NOO)
2. WHEN the Sales_Rep selects global target detail, THE Target_Module SHALL display target vs actual values and achievement percentage for each target metric: poin, 2in1, 3in1, OA (base and nominal), EC (base and nominal), and NOO (base and nominal)
3. WHEN the Sales_Rep selects category-level points, THE Target_Module SHALL display point targets, achievements, achievement percentage, and incentive values grouped by product category
4. WHEN the Sales_Rep selects product-level points, THE Target_Module SHALL display point targets and achievements for individual products, filterable by sub-category (Global, 2in1, 3in1) via a selection control
5. WHEN the Sales_Rep selects non-global product points, THE Target_Module SHALL display product-specific achievement values (capaian) per product that are independent of the global target structure
6. WHEN target data is synchronized from the server, THE Target_Module SHALL update local target records in DatabaseHelper
7. WHEN the Sales_Rep applies a month and year filter, THE Target_Module SHALL reload all target data for the selected period and update the displayed values across all tabs (Global, Poin, Produk, Customer)
8. IF the server fails to return target data, THEN THE Target_Module SHALL display an error message indicating data retrieval failure and hide the loading indicator

### Requirement 12: Reporting

**User Story:** As a Sales_Rep, I want to view reports on points earned and sales orders placed, so that I can monitor my daily performance.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the points report, THE Report_Module SHALL display a list of point entries showing area, customer name, date, product, quantity (dus and pcs), and points earned, filtered by a date range defaulting to the current date
2. WHEN the Sales_Rep opens the sales order report, THE Report_Module SHALL display a list of sales order entries showing order date, order number, area, customer name, product, quantity ordered, price, points, scheduled delivery date, delivery vehicle, delivery status, and delivery note number, filtered by a date range defaulting to the current date
3. WHEN the Sales_Rep applies a date range filter, THE Report_Module SHALL constrain the start date to be no more than 2 months before the end date, and the end date to be no earlier than the start date
4. WHEN the Sales_Rep selects an area filter, THE Report_Module SHALL allow further filtering by a specific customer within that area
5. WHEN report data is requested and server connectivity is available, THE Report_Module SHALL fetch report data from the server via ApiProvider
6. IF server connectivity is unavailable when report data is requested, THEN THE Report_Module SHALL display an error message indicating that the report requires a network connection
7. IF the server returns no matching records for the applied filters, THEN THE Report_Module SHALL display a message indicating no data is available for the selected criteria

### Requirement 13: Pre-Order Calculator

**User Story:** As a Sales_Rep, I want to estimate order totals before placing an official sales order, so that I can discuss pricing with the customer.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Calculator_Module, THE App SHALL allow selection of a customer and products from the local database using the same customer search and product selection interface as the sales order entry flow
2. WHEN the Sales_Rep adds products to the calculator, THE Calculator_Module SHALL compute each line-item total as (qty × unit price) + (pcs × per-piece price) using the current pricing stored in the local database, and display the product code, qty in dus, pcs, unit price, and line-item total for each entry
3. WHEN the Sales_Rep modifies quantities in the calculator, THE Calculator_Module SHALL recalculate line-item totals, applicable discounts, gross total, net total, and points within 1 second of the quantity change
4. WHEN the Sales_Rep saves a calculator estimate, THE Calculator_Module SHALL store the estimate header in tb_calc and line items in tb_calc_detail via DatabaseHelper, updating the existing record if the nota number already exists or inserting a new record otherwise
5. IF the Sales_Rep sets both qty and pcs to zero for a line item, THEN THE Calculator_Module SHALL remove that line item from the estimate
6. WHEN the Sales_Rep selects a saved estimate for conversion, THE Calculator_Module SHALL create a new official sales order pre-populated with the estimate's customer, products, quantities, and pricing, and THE Calculator_Module SHALL retain the original estimate in tb_calc
7. WHEN the Sales_Rep opens the calculator recap, THE Calculator_Module SHALL display all saved estimates for the current date with customer name, nota number, and total amount

### Requirement 14: Barcode Scanning

**User Story:** As a Sales_Rep, I want to scan product barcodes using the device camera, so that I can quickly identify products without manual search.

#### Acceptance Criteria

1. WHEN the Sales_Rep activates the scanner, THE Scanner_Module SHALL open the device camera with a barcode detection overlay within 3 seconds
2. WHEN a barcode is detected in the camera frame, THE Scanner_Module SHALL decode the barcode value and return it to the calling module
3. THE Scanner_Module SHALL support Code128, EAN-13, and QR code barcode formats
4. IF the device camera is unavailable or camera permission is denied, THEN THE Scanner_Module SHALL display an error message indicating camera access is required and close the scanner view
5. WHEN a barcode is successfully scanned, THE Scanner_Module SHALL close the camera view and pass the decoded value to the requesting screen
6. WHEN the Sales_Rep manually dismisses the scanner without scanning, THE Scanner_Module SHALL close the camera view and return to the requesting screen without a value
7. IF a decoded barcode value does not match any product in the local database, THEN THE Scanner_Module SHALL display a message indicating the product was not found and allow the Sales_Rep to scan again or dismiss the scanner

### Requirement 15: Stock Loading Request

**User Story:** As a Sales_Rep, I want to request stock loading for the delivery vehicle, so that inventory is allocated for my route.

#### Acceptance Criteria

1. WHEN the Sales_Rep creates a stock loading request, THE Stock_Loading_Module SHALL allow selection of a date, entry of an area/daerah name (maximum 100 characters), and addition of products with quantities in dus and pcs units from the local product list
2. WHEN the Sales_Rep adds or modifies a product line item, THE Stock_Loading_Module SHALL calculate and display the tonage for that item based on the product's tonage-per-dus value and pcs-to-dus conversion ratio from the local database
3. WHEN the Sales_Rep saves a stock loading request, THE Stock_Loading_Module SHALL generate a nota number using the format "LPMB/{branch_code}/{date}{kelilingan}" and store the request locally in DatabaseHelper with date, kelilingan, branch, area, product lines (product ID, quantity in dus, quantity in pcs), and Sales_Rep identifier
4. WHEN the Sales_Rep submits a product line with both quantity in dus and quantity in pcs equal to zero, THE Stock_Loading_Module SHALL remove that product from the stock loading request
5. WHEN network connectivity is available, THE Sync_Module SHALL upload pending stock loading requests to the server via ApiProvider
6. IF the server returns a non-success response when uploading a stock loading request, THEN THE Stock_Loading_Module SHALL display an error message indicating the server rejection reason and retain the local record for retry
7. WHEN the server confirms a stock loading request, THE Stock_Loading_Module SHALL update the local record sync status to confirmed and refresh the displayed product list with server-provided data

### Requirement 16: Average Purchase History

**User Story:** As a Sales_Rep, I want to view the average purchase history per customer per product, so that I can suggest appropriate order quantities.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Average_Purchase_Module, THE App SHALL display a region (daerah) selector and a customer name selector, where the customer list is filtered by the selected region
2. WHEN the Sales_Rep selects a customer and taps the search button, THE Average_Purchase_Module SHALL fetch product-level purchase history from the server via ApiProvider and display a list showing for each product: the product ID, last purchase date, total quantity, and average quantity
3. WHILE the Average_Purchase_Module is fetching data from the server, THE App SHALL display a loading indicator until the response is received or the request fails
4. IF the server returns no purchase history data for the selected customer, THEN THE Average_Purchase_Module SHALL display an empty list and show a message indicating no data is available
5. IF the server request fails, THEN THE Average_Purchase_Module SHALL clear the displayed list and show an error message indicating the failure reason
6. WHEN the Sales_Rep taps a sort option, THE Average_Purchase_Module SHALL sort the displayed list by product ID or by last purchase date in ascending or descending order as selected

### Requirement 17: Route Time Tracking

**User Story:** As a Sales_Rep, I want to record the start and end time of my delivery routes, so that route efficiency is measured.

#### Acceptance Criteria

1. WHEN the Sales_Rep starts a route, THE Route_Time_Module SHALL record the start timestamp in HH:mm format, the selected vehicle number (nokend) from the available vehicles list, and the Sales_Rep identifier
2. WHEN the Sales_Rep ends a route, THE Route_Time_Module SHALL record the end timestamp in HH:mm format, require that the route was previously started, and reject the end action if no start has been recorded for the current date
3. WHEN the Sales_Rep saves route time data, THE Route_Time_Module SHALL store the record in tb_sales_rekap via DatabaseHelper including vehicle number(s), fuel type (bbm), fuel cost (integer, 0 to 999,999,999), payment method for fuel, Sales_Rep identifier, branch code, and the start/end timestamps
4. WHEN network connectivity is available, THE Sync_Module SHALL upload pending route time records (those not yet synced) to the server via ApiProvider
5. IF the Sales_Rep attempts to start a new route when a route for the current date already has a start timestamp but no end timestamp, THEN THE Route_Time_Module SHALL prevent the action and display an error message indicating the current route must be ended first

### Requirement 18: Full Data Synchronization

**User Story:** As a Sales_Rep, I want to perform a full data synchronization with the server, so that my local data is up-to-date and my submitted data reaches headquarters.

#### Acceptance Criteria

1. WHEN the Sales_Rep initiates full synchronization, THE Sync_Module SHALL download master data (products, customers, areas, discounts, kelilingan, vehicles, banks) from the server via ApiProvider and persist each dataset to the corresponding local database table before proceeding to the next download step
2. WHEN the Sales_Rep initiates full synchronization, THE Sync_Module SHALL upload all pending transaction records (orders, samples, payments, attendance, PKB, gifts, competitor, rider costs, visit changes) identified by a statusSync value of '0' to the server, and mark each successfully uploaded record with statusSync '1'
3. WHILE synchronization is in progress, THE Sync_Module SHALL display progress feedback indicating the name of the current sync step and the numeric count of completed steps out of the total number of steps
4. IF a synchronization step fails due to a network error or server error response, THEN THE Sync_Module SHALL log the error with the failed step name, skip the failed step, and continue executing the remaining steps in sequence
5. WHEN synchronization completes, THE Sync_Module SHALL display a summary listing each sync step with its result status (successful or failed) and, for upload steps, the count of records synchronized
6. THE Sync_Module SHALL execute download steps before upload steps, and within each group SHALL process steps in a fixed predefined order to maintain data consistency (areas before customers, products before orders)
7. WHILE synchronization is in progress, THE Sync_Module SHALL disable all navigation controls and back-button actions to prevent the Sales_Rep from leaving the sync screen until synchronization completes or all steps have been attempted
8. IF the device has no network connectivity when the Sales_Rep initiates full synchronization, THEN THE Sync_Module SHALL display an error message indicating no network connection and SHALL NOT begin the synchronization sequence
9. WHEN a single synchronization step does not receive a server response within 30 seconds, THE Sync_Module SHALL treat that step as failed and proceed to the next step

### Requirement 19: Application Settings

**User Story:** As a Sales_Rep, I want to configure application settings, so that the App operates correctly for my device and route.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Settings_Module, THE App SHALL display current configuration values including server address (hostname or IPv4), port number, and device identifier (no_hp) as retrieved from the tb_setting table via DatabaseHelper
2. WHEN the Sales_Rep modifies a setting value and the value passes validation, THE Settings_Module SHALL persist the change to the tb_setting table via DatabaseHelper within 2 seconds
3. IF the Sales_Rep enters a server address that is not a valid IPv4 address (four dot-separated octets each 0–255) or a valid hostname (alphanumeric segments separated by dots, each segment 1–63 characters, total length at most 253 characters), THEN THE Settings_Module SHALL reject the input and display an error message indicating the expected format
4. IF the Sales_Rep enters a port value that is not a numeric integer in the range 1–65535, THEN THE Settings_Module SHALL reject the input and display an error message indicating the valid port range
5. WHEN the Sales_Rep saves valid server connection settings (address and port), THE Settings_Module SHALL update the ApiProvider base URL by calling setBaseUrl with the new address and port values so that subsequent API calls use the updated server
6. IF the Settings_Module fails to persist a setting change to the database, THEN THE Settings_Module SHALL display an error message indicating the save failure and retain the previously saved values

### Requirement 20: APK Update Mechanism

**User Story:** As a Sales_Rep, I want to update the App to the latest version without using the Play Store, so that I always have the current release.

#### Acceptance Criteria

1. WHEN the Sales_Rep opens the Update_Module or the App starts, THE Update_Module SHALL check the server for a newer APK version and, if a newer version is available, notify the Sales_Rep with the new version number
2. WHEN the Sales_Rep confirms the update, THE Update_Module SHALL download the APK file from the server within a timeout of 300 seconds and, upon successful download, initiate the Android package installer
3. WHILE the APK download is in progress, THE Update_Module SHALL display download progress as a percentage updated at least every 2 seconds
4. IF the APK download fails due to network error or timeout, THEN THE Update_Module SHALL display an error message indicating the failure reason and allow the Sales_Rep to retry up to 3 attempts
5. IF the device has insufficient storage space for the APK file, THEN THE Update_Module SHALL display an error message indicating the required free space and prevent the download from starting

### Requirement 21: Bluetooth Thermal Printing

**User Story:** As a Sales_Rep, I want to print receipts and documents on a Bluetooth thermal printer, so that customers receive physical transaction records.

#### Acceptance Criteria

1. WHEN the Sales_Rep initiates printing, THE Print_Service SHALL scan for paired Bluetooth thermal printers within 10 seconds and present a list of discovered printers for selection
2. WHEN the Sales_Rep selects a printer from the discovered list, THE Print_Service SHALL establish a Bluetooth connection to that printer within 5 seconds and format the document content using ESC/POS commands compatible with the connected printer's paper width
3. WHEN a document is ready to print, THE Print_Service SHALL format the content using predefined print templates for each supported document type: sales orders, notas, payment receipts, sample documents, PKH (visit change) documents, and denomination summaries
4. IF the Bluetooth printer is not paired or does not respond within 10 seconds, THEN THE Print_Service SHALL display an error message indicating the printer is unreachable and prompt the Sales_Rep to verify the printer is powered on and paired
5. WHEN printing completes successfully, THE Print_Service SHALL increment the print count (jmlCetak) for the associated transaction record by 1
6. IF the print job fails after transmission has started, THEN THE Print_Service SHALL display an error message indicating the print failure, retain the document in a ready-to-print state, and not increment the print count
7. THE Print_Service SHALL support printing for sales orders, notas, payment receipts, sample documents, PKH (visit change) documents, and denomination summaries

### Requirement 22: GPS and Location Tracking

**User Story:** As a Sales_Rep, I want the App to track my location during work hours, so that route compliance and visit verification are possible.

#### Acceptance Criteria

1. WHILE the Sales_Rep is logged in, THE Location_Service SHALL capture GPS coordinates every 60 seconds and store them in tb_logs via DatabaseHelper with the associated vehicle number and customer ID (if currently visiting)
2. WHEN the Location_Service captures a position, THE Location_Service SHALL record latitude and longitude (as a combined string in lokasi field), altitude, speed (kecepatan), accuracy in meters (akurasi), rotation (rotasi), mock-location flag (stat_mock as '1' or '0'), and root detection status (stat_root as '1' or '0')
3. WHEN a transaction requires location data, THE Location_Service SHALL provide the most recent valid GPS coordinates captured within the last 120 seconds; IF no valid coordinates exist within that window, THEN THE Location_Service SHALL attempt a fresh GPS acquisition with a 30-second timeout
4. IF GPS is disabled on the device, THEN THE Location_Service SHALL prompt the Sales_Rep to enable location services via a system dialog and pause location capture until GPS is enabled
5. THE Location_Service SHALL detect mock-location providers by checking the Android mock location API and flag the record with stat_mock '1' if a mock provider is active
6. WHEN network connectivity is available, THE Sync_Module SHALL upload pending location logs (tb_logs records not yet synced) to the server via ApiProvider

### Requirement 23: Network Connectivity Monitoring

**User Story:** As a Sales_Rep, I want the App to monitor network connectivity, so that sync operations are triggered when connectivity is restored.

#### Acceptance Criteria

1. WHILE the App is running, THE Network_Monitor SHALL subscribe to platform connectivity change events and report the current state (connected_wifi, connected_mobile, or disconnected) within 5 seconds of any change
2. WHEN network connectivity changes from disconnected to connected, THE Network_Monitor SHALL notify registered listeners of the connectivity change including the connectivity type (WiFi or mobile data) within 5 seconds of the state change
3. WHEN network connectivity is lost, THE Network_Monitor SHALL notify registered listeners to pause network-dependent operations within 5 seconds of the state change
4. THE Network_Monitor SHALL include the connectivity type (WiFi or mobile data) in every connectivity state notification sent to listeners
5. WHEN the App starts, THE Network_Monitor SHALL determine and report the initial connectivity state to all registered listeners before any sync operation is attempted
6. IF connectivity state changes more than 3 times within 10 seconds, THEN THE Network_Monitor SHALL debounce notifications and deliver only the final stable state after the fluctuations settle for at least 5 seconds

### Requirement 24: Security — Root Detection

**User Story:** As a Sales_Rep, I want the App to detect compromised devices, so that data integrity is maintained.

#### Acceptance Criteria

1. WHEN the App starts, THE Root_Detector SHALL check the device for root access indicators and cache the result as a boolean status (rooted or not rooted) for the duration of the session
2. WHEN a location log is captured, THE Root_Detector SHALL provide the cached root detection status as a string value ("1" for rooted, "0" for not rooted) for inclusion in the log record's stat_root field
3. THE Root_Detector SHALL check for root indicators including: su binary presence in known system paths, busybox binary presence, root management app packages installed, root cloaking app packages installed, dangerous system properties (ro.debuggable=1, ro.secure=0), test-keys in build tags, and system partition write access
4. IF the root detection check encounters an error during execution, THEN THE Root_Detector SHALL default the status to "1" (rooted) to maintain a fail-safe posture for data integrity

### Requirement 25: Security — AES Encryption

**User Story:** As a Sales_Rep, I want sensitive data to be encrypted, so that credentials and tokens are protected on the device.

#### Acceptance Criteria

1. WHEN the App stores sensitive data (passwords, tokens, or API keys) locally, THE Encryption_Service SHALL encrypt the data using AES-128 in CBC mode with PKCS7 padding before writing to storage
2. WHEN the App reads encrypted data, THE Encryption_Service SHALL decrypt the data using the same AES-128 CBC algorithm and return the plaintext to the caller
3. THE Encryption_Service SHALL use a key derivation method and initialization vector (IV) compatible with the existing Java AESUtil implementation to ensure interoperability between Flutter and server-side decryption
4. IF decryption fails due to corrupted data or mismatched keys, THEN THE Encryption_Service SHALL return null and log the error without crashing the application

### Requirement 26: Crash Reporting

**User Story:** As a Sales_Rep, I want unhandled errors to be reported automatically, so that the development team can identify and fix issues.

#### Acceptance Criteria

1. WHEN an unhandled exception occurs, THE Crash_Reporter SHALL capture the exception type, error message, and stack trace and send them to Firebase Crashlytics
2. WHEN the App starts, THE Crash_Reporter SHALL initialize Firebase Crashlytics with the current user identifier and app version
3. THE Crash_Reporter SHALL attach custom keys to each crash report: sales name, device ID, and current route
4. THE Crash_Reporter SHALL capture unhandled exceptions from Flutter framework errors, Dart asynchronous zone errors, and platform-level (Android) crashes
5. IF network connectivity is unavailable at the time of a crash, THEN THE Crash_Reporter SHALL queue the crash report locally and send it to Firebase Crashlytics when connectivity is restored

### Requirement 27: Background Connectivity Service

**User Story:** As a Sales_Rep, I want network state changes to be detected even when the App is in the background, so that sync can resume when connectivity returns.

#### Acceptance Criteria

1. WHILE the App is running in the foreground or background, THE Network_Monitor SHALL detect connectivity state changes (connected to disconnected, or disconnected to connected) within 30 seconds of the change occurring and record the new state internally
2. WHEN network connectivity changes from disconnected to connected while the App is in the background, THE Network_Monitor SHALL queue a connectivity-restored event so that the Sync_Module is notified to upload pending transaction records when the App next resumes
3. WHEN the App transitions from background to foreground with available connectivity and a queued connectivity-restored event, THE Network_Monitor SHALL deliver the connectivity-restored event to the Sync_Module within 5 seconds of the transition, triggering upload of pending transaction records
4. IF the operating system terminates the background monitoring service, THEN THE Network_Monitor SHALL re-register connectivity listeners when the App returns to the foreground and immediately check the current connectivity state

### Requirement 28: Data Models Migration

**User Story:** As a Sales_Rep, I want all transaction types to have proper data models, so that data is correctly structured for local storage and server communication.

#### Acceptance Criteria

1. THE App SHALL define Dart model classes for all transaction types: DataAbsen, DataBiayaRider, DataBiayaRiderRinci, DataHadiah, DataKompetitor, DataPkb, DataSampel, DataTagihan, DataTarget2Customer, DataTarget2Global, DataTarget2Poin, DataTarget2PoinKategori, DataTarget2PoinProduk, DataTarget2Produk, DataTracking, DataMintaMuat, DataRataAmbil, DataOrder, DataNota, DataCetakNota, DataDenominasi, DataLaporanso, DataUbahkunjung, and DataUbahkunjungDetail
2. THE App SHALL implement a fromJson factory constructor and a toJson method on each model class, where fromJson accepts a Map<String, dynamic> and toJson returns a Map<String, dynamic> suitable for API serialization
3. THE App SHALL implement a fromMap factory constructor and a toMap method on each model class, where fromMap accepts a Map<String, dynamic> and toMap returns a Map<String, dynamic> suitable for SQLite database operations
4. IF a JSON or Map field is null or missing during deserialization, THEN THE App SHALL assign a type-appropriate default value (empty string for String fields, 0 for int fields, 0.0 for double fields) rather than throwing an exception
5. FOR each model class, calling fromJson(instance.toJson()) SHALL produce an object whose fields are all equal to the original instance, and calling fromMap(instance.toMap()) SHALL produce an object whose fields are all equal to the original instance

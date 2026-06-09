# Requirements Document

## Introduction

This document specifies the requirements for closing 12 major functionality gaps between the native Android Java implementation (MainActivity.java ~11,600 lines + SalesOrderActivity.java ~9,000 lines) and the Flutter migration (irasasales_flutter). The Flutter app already has base infrastructure (GetX state management, SQLite via DatabaseHelper, shared_preferences, ApiProvider, NetworkMonitor, PrintService, ScannerController, CrashReporter) but these services are not yet wired into business logic flows that existed in the native version.

## Glossary

- **Sales_Order_Entry_Controller**: The GetX controller managing sales order creation and editing flow (`SalesOrderEntryController`)
- **ApiProvider**: The Dio-based REST client responsible for all server communication
- **DatabaseHelper**: The SQLite database access layer providing local persistence
- **PrintService**: The BLE thermal printer service using flutter_blue_plus
- **ScannerController**: The barcode scanning controller using mobile_scanner
- **NetworkMonitor**: The connectivity monitoring service using connectivity_plus
- **CrashReporter**: The Firebase Crashlytics reporting service
- **Kunci_Harga_Service**: The service responsible for managing server-synced price lock states per customer per product
- **Lembar_Kelilingan_Service**: The service responsible for fetching and processing route delivery sheets
- **Payment_Bottom_Sheet**: The interactive dual-method payment dialog shown during nota/SO checkout
- **Diskon_Akumulasi_Service**: The service responsible for fetching and applying accumulated discount breakdowns
- **Selisih_Manager**: The component managing goods discrepancy (barang turun) tracking and correction
- **Promo_Poin_Service**: The service managing server-synced promo point data with local caching
- **Promo_Harga_Sync_Service**: The service ensuring promo pricing consistency across different route sheets for the same customer
- **Nota**: A sales invoice/transaction document
- **SO**: Sales Order
- **BS**: Barang Sisa (returned/damaged goods)
- **Kelilingan**: Route sheet / delivery round
- **EDC**: Electronic Data Capture (card payment terminal)
- **Poin**: Loyalty points earned per transaction

## Requirements

### Requirement 1: Kunci Harga (Price Lock) Mechanism

**User Story:** As a sales representative, I want the system to enforce server-synced price locks for specific customer-product combinations, so that locked prices cannot be overridden locally and pricing remains consistent with head office decisions.

#### Acceptance Criteria

1. WHEN the Sales_Order_Entry_Controller initializes for a customer, THE Kunci_Harga_Service SHALL call the getKunciHargaCust API endpoint to retrieve all price lock entries for that customer
2. WHEN a price lock entry exists for a selected product-customer combination, THE Sales_Order_Entry_Controller SHALL use the locked price as the product price and prevent manual price override
3. WHILE a price lock is active for a product-customer combination, THE Sales_Order_Entry_Controller SHALL hide the "harga lama" checkbox for that product
4. WHEN the user confirms a price lock change, THE Kunci_Harga_Service SHALL call the postKunciHargaCust API endpoint to persist the lock state on the server
5. THE Kunci_Harga_Service SHALL store retrieved price lock data in the local database keyed by customer ID and product ID
6. WHEN the getKunciHargaCust API call fails, THE Kunci_Harga_Service SHALL fall back to locally cached price lock data
7. IF a price lock record references a product not present in the local product table, THEN THE Kunci_Harga_Service SHALL skip that entry and log a warning via CrashReporter

### Requirement 2: Lembar Kelilingan (Route Sheet) Processing

**User Story:** As a sales representative, I want to fetch and process route delivery sheets, so that I can track sold items, returns picked up, and returns dropped for each route.

#### Acceptance Criteria

1. WHEN the user opens the route sheet view, THE Lembar_Kelilingan_Service SHALL call the getListLembarKelilingan API endpoint for the current date and vehicle number
2. THE Lembar_Kelilingan_Service SHALL categorize route sheet entries into three groups: Terjual (sold), BS_Naik (returns picked up), and BS_Turun (returns dropped)
3. WHEN route sheet data is received from the API, THE Lembar_Kelilingan_Service SHALL persist entries into the local LembarKelilinganTable
4. THE Lembar_Kelilingan_Service SHALL match route sheet items to corresponding isi nota entries by product ID and customer ID
5. WHEN a route sheet entry cannot be matched to any existing nota entry, THE Lembar_Kelilingan_Service SHALL flag that entry as unmatched and display a warning indicator
6. IF the getListLembarKelilingan API call fails, THEN THE Lembar_Kelilingan_Service SHALL display a retry option and load previously cached data from LembarKelilinganTable
7. THE Lembar_Kelilingan_Service SHALL calculate running totals per category (total Terjual, total BS_Naik, total BS_Turun) and display summary counts

### Requirement 3: Payment Bottom Sheet during Nota/SO Checkout

**User Story:** As a sales representative, I want to specify payment method(s) during nota/SO checkout including split payments, so that payment information is captured at the point of sale rather than requiring a separate billing step.

#### Acceptance Criteria

1. WHEN the user taps the checkout/save button in Sales_Order_Entry_Controller, THE Payment_Bottom_Sheet SHALL appear as a modal bottom sheet dialog
2. THE Payment_Bottom_Sheet SHALL support dual payment method selection allowing simultaneous use of two methods (e.g., Tunai + EDC)
3. WHEN a dual payment is configured, THE Payment_Bottom_Sheet SHALL require the sum of both payment amounts to equal the transaction total
4. WHEN EDC is selected as a payment method, THE Payment_Bottom_Sheet SHALL display a bank selection dropdown populated from tb_bank_cust and a proof reference text field
5. THE Payment_Bottom_Sheet SHALL display the transaction total, split amount fields, and remaining balance in real time as amounts are entered
6. WHEN the user confirms payment in the Payment_Bottom_Sheet, THE Sales_Order_Entry_Controller SHALL save the payment method details (cara_bayar, bank, bukti, split amounts) alongside the order record
7. IF the user dismisses the Payment_Bottom_Sheet without confirming, THEN THE Sales_Order_Entry_Controller SHALL not save the order and return to the cart view

### Requirement 4: Diskon Akumulasi Detail Flow

**User Story:** As a sales representative, I want to view accumulated discount breakdowns and apply them to the current transaction, so that eligible customers receive their earned discount benefits with full transparency.

#### Acceptance Criteria

1. WHEN the user requests accumulated discount details, THE Diskon_Akumulasi_Service SHALL call the hitDiskonAkumulasi API endpoint for the selected customer
2. THE Diskon_Akumulasi_Service SHALL parse and display the breakdown fields: totalPoin, nominalTransaksi, nominalDiskon, nominalPakai, and sisa
3. WHEN the user confirms applying the accumulated discount, THE Sales_Order_Entry_Controller SHALL subtract nominalPakai from the transaction total
4. THE Diskon_Akumulasi_Service SHALL enforce a cooldown timer of 5 to 10 seconds between consecutive API calls to hitDiskonAkumulasi to prevent server overload
5. WHILE the cooldown timer is active, THE Diskon_Akumulasi_Service SHALL disable the accumulated discount button and display remaining cooldown time
6. WHEN the feature flag isFiturAkumulasiAktif is false, THE Sales_Order_Entry_Controller SHALL hide the accumulated discount button from the UI
7. IF the hitDiskonAkumulasi API call fails, THEN THE Diskon_Akumulasi_Service SHALL display an error message and retain the previous transaction total without modification

### Requirement 5: Print Invocation from Business Logic

**User Story:** As a sales representative, I want receipts to print automatically after saving a nota/SO based on my print settings, so that I can hand physical copies to customers without manual print steps.

#### Acceptance Criteria

1. WHEN a sales order is saved successfully and the PRINT_SO setting is enabled, THE Sales_Order_Entry_Controller SHALL invoke PrintService to print the SO receipt
2. WHEN a nota is saved successfully and the PRINT_NOTA setting is enabled, THE Sales_Order_Entry_Controller SHALL invoke PrintService to print the nota receipt
3. THE Sales_Order_Entry_Controller SHALL read print toggle settings (BLUE_PRINT, PRINT_SO, PRINT_NOTA, PRINT_TAGIHAN) from shared_preferences before invoking PrintService
4. WHEN a print operation is already in progress, THE Sales_Order_Entry_Controller SHALL queue the new print request and process it after the current operation completes (concurrency guard)
5. THE Sales_Order_Entry_Controller SHALL provide a reprint button that invokes PrintService with the same document data for the last saved order
6. WHEN PrintService completes a print operation, THE Sales_Order_Entry_Controller SHALL increment the print counter (jmlcetak) for that document in the local database
7. IF PrintService reports a connection failure, THEN THE Sales_Order_Entry_Controller SHALL display an error message and offer retry or skip options

### Requirement 6: Barcode Scan Deep Integration

**User Story:** As a sales representative, I want to scan product and customer barcodes directly within the nota/SO flow, so that I can quickly add items or select customers without manual search.

#### Acceptance Criteria

1. WHEN the user activates the barcode scanner within the SO flow, THE Sales_Order_Entry_Controller SHALL invoke ScannerController and track the scan origin via isFromScan flag
2. WHEN isScanCust mode is active and a barcode is scanned, THE ScannerController SHALL resolve the barcode to a customer record and set selectedCustomer in Sales_Order_Entry_Controller
3. WHEN a product barcode is scanned in normal mode, THE ScannerController SHALL resolve the barcode to a product record and set selectedProduct in Sales_Order_Entry_Controller
4. WHEN returning from a scan result, THE Sales_Order_Entry_Controller SHALL restore full context including customer, daerah, cart state, pricing mode, and all form field values
5. WHEN a scan completes successfully with isFromScan flag active and auto-print is enabled, THE Sales_Order_Entry_Controller SHALL automatically invoke PrintService after adding the scanned item to cart
6. IF a scanned barcode cannot be resolved to any product or customer record, THEN THE ScannerController SHALL display an "item not found" message and return focus to the scanner
7. THE Sales_Order_Entry_Controller SHALL pass scan context parameters (customer ID, daerah, nonota, pricing mode, cart state) to ScannerController to enable round-trip continuity

### Requirement 7: Selisih/Barang Turun UI and Logic

**User Story:** As a sales representative, I want to manage goods discrepancies (selisih) between loaded and delivered quantities, so that I can track shortages and link correction orders for accurate inventory reconciliation.

#### Acceptance Criteria

1. THE Selisih_Manager SHALL track three quantities per product in the route: iPcsisi (loaded), iPcsturun (dropped/delivered), and iSelisih (discrepancy = iPcsisi - iPcsturun)
2. WHEN a discrepancy is detected for a product (iSelisih is non-zero), THE Selisih_Manager SHALL display the discrepancy in the Barang Turun UI with product name and quantity difference
3. WHEN a correction order is created for a discrepancy, THE Selisih_Manager SHALL link it via sNonotaSelisih field referencing the original nota number
4. WHEN the user requests discrepancy details for a specific product, THE Selisih_Manager SHALL call the ambilBarangTurunDetail API endpoint with the product and route parameters
5. WHEN an order linked via sNonotaSelisih is cancelled, THE Selisih_Manager SHALL clear the selisih entries associated with that correction order and restore original discrepancy state
6. THE Selisih_Manager SHALL prevent creating duplicate correction orders for the same discrepancy entry
7. IF the ambilBarangTurunDetail API call fails, THEN THE Selisih_Manager SHALL display locally calculated discrepancy values from LembarKelilinganTable data

### Requirement 8: Check Active Discount Status in SO Flow

**User Story:** As a sales representative, I want the system to automatically check whether accumulated discounts are currently active when creating a sales order, so that the discount feature is only available when the server confirms it is active.

#### Acceptance Criteria

1. WHEN the Sales_Order_Entry_Controller initializes (onCreate), THE Sales_Order_Entry_Controller SHALL call the checkDiskonStatus API endpoint with the current date
2. THE Sales_Order_Entry_Controller SHALL enforce a 10-minute throttle between consecutive checkDiskonStatus API calls for the same date
3. WHEN a checkDiskonStatus result is received, THE Sales_Order_Entry_Controller SHALL cache the result locally with a same-day expiry timestamp
4. WHILE a cached same-day checkDiskonStatus result exists and the throttle period has not elapsed, THE Sales_Order_Entry_Controller SHALL use the cached result instead of making a new API call
5. WHEN the checkDiskonStatus API returns an active status, THE Sales_Order_Entry_Controller SHALL set the isDiskonAkumulasiActive flag to true enabling the accumulated discount button
6. WHEN the checkDiskonStatus API returns an inactive status, THE Sales_Order_Entry_Controller SHALL set the isDiskonAkumulasiActive flag to false and hide the accumulated discount UI
7. IF the checkDiskonStatus API call fails and no cached result exists, THEN THE Sales_Order_Entry_Controller SHALL default isDiskonAkumulasiActive to false

### Requirement 9: Promo Poin Server Sync

**User Story:** As a sales representative, I want promo point data to be synced from the server and validated locally, so that I can apply correct promo points during order entry with up-to-date quotas and date-based validity.

#### Acceptance Criteria

1. THE Promo_Poin_Service SHALL maintain a local PromoPoinTable storing server-synced promo point records with fields for product ID, start date, end date, poin value, satuan, and sisapromopoin (remaining quota)
2. WHEN promo point data is synced from the server, THE Promo_Poin_Service SHALL compare server records against local PromoPoinTable and update changed or new entries
3. WHEN a product is selected in Sales_Order_Entry_Controller, THE Promo_Poin_Service SHALL query getPoinProduk to retrieve the promo poin value for that product
4. THE Promo_Poin_Service SHALL validate promo period using getPoinTanggal ensuring the current transaction date falls within the promo start and end dates
5. THE Promo_Poin_Service SHALL query getPoinSatuan to determine the applicable point unit (per peti, per pcs) for calculation
6. WHEN the remaining quota (sisapromopoin) for a promo reaches zero, THE Promo_Poin_Service SHALL disable promo poin selection for that product and display a quota exhausted indicator
7. IF server sync fails, THEN THE Promo_Poin_Service SHALL use locally cached PromoPoinTable data and mark the data staleness with last-sync timestamp display

### Requirement 10: Crashlytics Per-Item Logging

**User Story:** As a developer, I want detailed per-item transaction data logged to Crashlytics during SO creation, so that crash reports contain full context for diagnosing order-related issues.

#### Acceptance Criteria

1. WHEN the Sales_Order_Entry_Controller saves a sales order, THE CrashReporter SHALL log per-product custom keys using the pattern barang_0, barang_1, barang_2 for each cart item
2. THE CrashReporter SHALL include harga (price), qty (quantity), and poin (points) values in each per-product key entry
3. THE CrashReporter SHALL log transaction summary keys: total_barang (item count), sub_total (bruto), total (netto), and metode_bayar (payment method)
4. THE Sales_Order_Entry_Controller SHALL invoke CrashReporter logging before the database insert/update operation to ensure context is captured even if the save operation fails
5. THE CrashReporter SHALL format per-item keys as structured strings containing product ID, harga, qty, and poin separated by a consistent delimiter
6. WHEN a sales order has more than 50 items, THE CrashReporter SHALL log only the first 50 items and add a truncation indicator key (barang_truncated = true)
7. IF CrashReporter logging throws an exception, THEN THE Sales_Order_Entry_Controller SHALL catch the exception silently and proceed with the save operation without interruption

### Requirement 11: Network Offline Guards in SO Flow

**User Story:** As a sales representative, I want the sales order flow to gracefully handle offline conditions, so that I am warned about unavailable features and prevented from triggering operations that require network connectivity.

#### Acceptance Criteria

1. WHEN the Sales_Order_Entry_Controller initializes, THE Sales_Order_Entry_Controller SHALL subscribe to NetworkMonitor connectivity state changes
2. WHILE NetworkMonitor reports disconnected state, THE Sales_Order_Entry_Controller SHALL display a persistent "Mode Offline aktif" warning indicator in the UI
3. WHILE NetworkMonitor reports disconnected state, THE Sales_Order_Entry_Controller SHALL disable sync-dependent operations (price lock sync, discount status check, promo poin sync)
4. WHILE NetworkMonitor reports disconnected state, THE Sales_Order_Entry_Controller SHALL disable payment methods that require server validation (EDC, Transfer, QRIS) and allow only Tunai
5. WHILE NetworkMonitor reports disconnected state, THE Sales_Order_Entry_Controller SHALL disable order cancellation that requires server confirmation
6. WHEN NetworkMonitor transitions from disconnected to connected state, THE Sales_Order_Entry_Controller SHALL re-enable previously disabled features and remove the offline warning indicator
7. THE Sales_Order_Entry_Controller SHALL respect the user's explicit offline mode setting from shared_preferences, treating manual offline mode identically to detected disconnection

### Requirement 12: Promo Harga Cross-Route Sync

**User Story:** As a sales representative, I want promo pricing to be synchronized across different route sheets for the same customer, so that promotional quantities are not double-claimed when serving the same customer from different kelilingan.

#### Acceptance Criteria

1. WHEN a promo-priced item is added to an order, THE Promo_Harga_Sync_Service SHALL check all route sheets (kelilingan) for the same customer on the same day to calculate total promo quantity already claimed
2. THE Promo_Harga_Sync_Service SHALL compare promo quantities from different kelilingan using the sinkronPromoHargaJenisOrderBedaKelilinganSama logic to determine remaining promo eligibility
3. WHEN the combined promo quantity across all kelilingan exceeds the promo limit for a product-customer combination, THE Promo_Harga_Sync_Service SHALL apply regular pricing to the excess quantity
4. THE Promo_Harga_Sync_Service SHALL query local order records across all kelilingan for the same date and customer before applying promo pricing
5. WHEN a promo-eligible order is cancelled on one kelilingan, THE Promo_Harga_Sync_Service SHALL recalculate available promo quota for the same customer on other kelilingan
6. THE Promo_Harga_Sync_Service SHALL store cross-route promo tracking data locally to enable offline promo limit enforcement
7. IF cross-route data is stale (last sync older than current session start), THEN THE Promo_Harga_Sync_Service SHALL display a staleness warning and recommend manual sync before applying promo pricing

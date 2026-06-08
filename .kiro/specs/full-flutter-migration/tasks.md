# Implementation Plan: Full Flutter Migration

## Overview

This plan covers the migration of all remaining native Android Java modules to Flutter for the irasasales app. The implementation follows the established GetX architecture pattern (binding + controller + view) with Dio for networking and sqflite for local storage. Infrastructure services are implemented first, followed by data models, then feature modules in dependency order, and finally the full sync orchestration and wiring.

## Tasks

- [x] 1. Infrastructure Services
  - [x] 1.1 Implement NetworkMonitor service
    - Create `lib/services/network_monitor.dart`
    - Implement `GetxService` with `connectivity_plus` subscription
    - Implement `ConnectivityState` enum (connectedWifi, connectedMobile, disconnected)
    - Implement debounce logic (5-second settle after 3+ changes in 10 seconds)
    - Implement listener registration/unregistration pattern
    - Implement initial state detection on init
    - Implement background-to-foreground connectivity-restored event queuing
    - _Requirements: 23.1, 23.2, 23.3, 23.4, 23.5, 23.6, 27.1, 27.2, 27.3, 27.4_

  - [x] 1.2 Implement LocationService
    - Create `lib/services/location_service.dart`
    - Implement `GetxService` with `geolocator` + `geocoding` plugins
    - Implement `capturePosition()` with 30-second timeout
    - Implement periodic capture (60-second interval) storing to tb_logs
    - Capture latitude, longitude, altitude, speed, accuracy, rotation, mock-location flag
    - Implement mock-location detection via Android mock location API
    - Implement GPS disabled prompt via system dialog
    - Implement `getCurrentLocation()` with 120-second recency check and fallback fresh acquisition
    - _Requirements: 22.1, 22.2, 22.3, 22.4, 22.5, 1.3_

  - [x] 1.3 Implement RootDetector service
    - Create `lib/services/root_detector.dart`
    - Implement `GetxService` with method channel to native Android
    - Check for: su binary, busybox, root management apps, cloaking apps, dangerous properties, test-keys, system partition write access
    - Cache result as boolean for session duration
    - Default to "rooted" (fail-safe) on detection error
    - Provide `statusString` getter returning "1" or "0"
    - _Requirements: 24.1, 24.2, 24.3, 24.4_

  - [x] 1.4 Implement EncryptionService
    - Create `lib/services/encryption_service.dart`
    - Implement static `encrypt(plaintext, key)` and `decrypt(ciphertext, key)` methods
    - Use AES-128 CBC mode with PKCS7 padding via `encrypt` package
    - Implement key derivation and IV generation compatible with Java AESUtil
    - Return null on decryption failure without crashing
    - _Requirements: 25.1, 25.2, 25.3, 25.4_

  - [x]* 1.5 Write property test for EncryptionService round-trip
    - **Property 4: AES encryption round-trip**
    - Create `test/services/encryption_service_test.dart`
    - Generate random non-empty plaintext strings and valid 16-byte keys
    - Assert `decrypt(encrypt(plaintext, key), key) == plaintext` for all inputs
    - **Validates: Requirements 25.1, 25.2**

  - [x] 1.6 Implement CrashReporter service
    - Create `lib/services/crash_reporter.dart`
    - Implement `GetxService` with `firebase_crashlytics` initialization
    - Set user identifier, device ID, and current route as custom keys
    - Capture Flutter framework errors, Dart zone errors, and platform crashes
    - Queue reports locally when offline, send when connectivity restored
    - _Requirements: 26.1, 26.2, 26.3, 26.4, 26.5_

  - [x] 1.7 Implement PrintService
    - Create `lib/services/print_service.dart`
    - Implement `GetxService` with `flutter_blue_plus` for BLE communication
    - Implement printer scanning (10-second timeout) and connection (5-second timeout)
    - Implement ESC/POS formatting for: sales orders, notas, payment receipts, sample docs, PKH docs, denomination summaries
    - Implement `printDocument()` with document type routing
    - Implement print count increment (`jmlCetak`) on success
    - Handle connection failures and print failures with appropriate error messages
    - _Requirements: 21.1, 21.2, 21.3, 21.4, 21.5, 21.6, 21.7_

  - [x] 1.8 Register service initialization in app startup
    - Update `main.dart` or initial binding to call `initServices()`
    - Initialize in order: NetworkMonitor → LocationService → RootDetector → CrashReporter
    - Lazy-initialize PrintService
    - _Requirements: 23.5, 22.1, 24.1, 26.2_

- [x] 2. Data Models
  - [x] 2.1 Create all new data model classes
    - Create `lib/data/models/data_absen.dart` — DataAbsen with fromJson/toJson/fromMap/toMap
    - Create `lib/data/models/data_biaya_rider.dart` — DataBiayaRider
    - Create `lib/data/models/data_biaya_rider_rinci.dart` — DataBiayaRiderRinci
    - Create `lib/data/models/data_hadiah.dart` — DataHadiah
    - Create `lib/data/models/data_kompetitor.dart` — DataKompetitor
    - Create `lib/data/models/data_pkb.dart` — DataPkb
    - Create `lib/data/models/data_sampel.dart` — DataSampel
    - Create `lib/data/models/data_tagihan.dart` — DataTagihan
    - Create `lib/data/models/data_target_models.dart` — DataTarget2Global, DataTarget2Poin, DataTarget2PoinKategori, DataTarget2PoinProduk, DataTarget2Customer, DataTarget2Produk
    - Create `lib/data/models/data_tracking.dart` — DataTracking
    - Create `lib/data/models/data_minta_muat.dart` — DataMintaMuat, DataMintaMuatDetail
    - Create `lib/data/models/data_rata_ambil.dart` — DataRataAmbil
    - Create `lib/data/models/data_laporanso.dart` — DataLaporanso
    - Create `lib/data/models/data_cetak_nota.dart` — DataCetakNota
    - Create `lib/data/models/data_denominasi.dart` — DataDenominasi
    - Create `lib/data/models/data_ubahkunjung.dart` — DataUbahkunjung
    - Create `lib/data/models/data_ubahkunjung_detail.dart` — DataUbahkunjungDetail
    - All models implement null-safe defaults (empty string for String, 0 for int, 0.0 for double)
    - Update barrel export in `lib/data/models/models.dart`
    - _Requirements: 28.1, 28.2, 28.3, 28.4, 28.5_

  - [x]* 2.2 Write property tests for model JSON round-trip
    - **Property 1: Model JSON serialization round-trip**
    - Create `test/models/model_roundtrip_property_test.dart`
    - For each model class, generate random valid instances
    - Assert `fromJson(instance.toJson())` produces equal fields
    - **Validates: Requirements 28.2, 28.5**

  - [x]* 2.3 Write property tests for model Map round-trip
    - **Property 2: Model Map serialization round-trip**
    - Add to `test/models/model_roundtrip_property_test.dart`
    - For each model class, generate random valid instances
    - Assert `fromMap(instance.toMap())` produces equal fields
    - **Validates: Requirements 28.3, 28.5**

  - [x]* 2.4 Write property test for model null-safety deserialization
    - **Property 3: Model deserialization null safety**
    - Add to `test/models/model_roundtrip_property_test.dart`
    - Generate Maps with arbitrarily null or missing fields
    - Assert no exception is thrown and defaults are applied
    - **Validates: Requirements 28.4**

- [x] 3. ApiProvider Extensions
  - [x] 3.1 Add attendance and location sync endpoints
    - Add `syncAbsen()` and `syncLogs()` methods to ApiProvider
    - _Requirements: 1.5, 22.6_

  - [x] 3.2 Add sample and marketing sample endpoints
    - Add `syncSampel()`, `getConfirmSampel()`, `syncSampelMarketing()`, `getSampelMarketingStatus()` to ApiProvider
    - _Requirements: 2.6, 2.7, 3.7_

  - [x] 3.3 Add payment, billing, PKB, gift, competitor, rider cost endpoints
    - Add `syncBayarTagihan()`, `syncPkb()`, `syncHadiah()`, `syncKompetitor()`, `syncBiayaRider()` to ApiProvider
    - _Requirements: 4.7, 6.7, 7.6, 8.5, 9.8_

  - [x] 3.4 Add visit, stock loading, route time endpoints
    - Add `syncUbahKunjung()`, `syncMintaMuat()`, `syncSalesRekap()` to ApiProvider
    - _Requirements: 10.6, 15.5, 17.4_

  - [x] 3.5 Add target, report, average purchase, and update endpoints
    - Add `getTargetGlobal()`, `getTargetPoin()`, `getTargetPoinKategori()`, `getTargetPoinProduk()` to ApiProvider
    - Add `getLaporanPoin()`, `getLaporanSO()`, `getRataAmbil()` to ApiProvider
    - Add `checkApkVersion()`, `getApkDownloadUrl()` to ApiProvider
    - _Requirements: 11.6, 12.5, 16.2, 20.1_

- [x] 4. Checkpoint - Core infrastructure and data layer
  - Ensure all tests pass, ask the user if questions arise.

- [x] 5. Feature Module: Attendance
  - [x] 5.1 Implement Attendance module (binding + controller + view)
    - Create `lib/presentation/attendance/attendance_binding.dart`
    - Create `lib/presentation/attendance/attendance_controller.dart`
    - Implement location capture via LocationService with 30-second timeout
    - Implement `submitAttendance()` storing to DatabaseHelper with GPS data and mock-location status
    - Display current date (yyyy-MM-dd), time (HH:mm:ss), and GPS coordinates within 5 seconds
    - Handle GPS timeout with error message and submission prevention
    - Create `lib/presentation/attendance/attendance_view.dart` with attendance form UI
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6_

- [x] 6. Feature Module: Sample
  - [x] 6.1 Implement Sample module (binding + controller + view)
    - Create `lib/presentation/sample/sample_binding.dart`
    - Create `lib/presentation/sample/sample_controller.dart`
    - Implement customer selection list and product selection from local DB
    - Implement `addSampleItem()` capturing product code, qty (dus/pcs), expiry date, production code
    - Implement validation (customer selected, at least one product added)
    - Implement `generateSampleNota()` with date-based prefix + 2-digit sequential suffix
    - Implement `saveSample()` to DatabaseHelper
    - Implement recap view showing entries grouped by customer for current date
    - Create `lib/presentation/sample/sample_view.dart` (entry + recap views)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8_

  - [x]* 6.2 Write property test for sample nota generation format
    - **Property 8 (partial): Generated identifier format — sample nota**
    - Create `test/validation/id_generation_property_test.dart`
    - Generate random valid dates and sequence numbers
    - Assert format matches date-prefix + 2-digit suffix pattern
    - **Validates: Requirements 2.4**

- [x] 7. Feature Module: Marketing Sample
  - [x] 7.1 Implement Marketing Sample module (binding + controller + view)
    - Create `lib/presentation/marketing_sample/marketing_sample_binding.dart`
    - Create `lib/presentation/marketing_sample/marketing_sample_controller.dart`
    - Implement customer/product selection with quantity input (dus/pcs)
    - Implement validation (at least one product with qty > 0)
    - Implement save with pending status, timestamp, Sales_Rep ID
    - Implement recap view with status display (pending, approved, rejected)
    - Implement status update from server sync
    - Create `lib/presentation/marketing_sample/marketing_sample_view.dart` (entry, recap, approved views)
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7_

- [x] 8. Feature Module: Payment
  - [x] 8.1 Implement Payment module (binding + controller + view)
    - Create `lib/presentation/payment/payment_binding.dart`
    - Create `lib/presentation/payment/payment_controller.dart`
    - Implement customer selection from local DB
    - Implement payment detail capture: amount, method (Tunai/EDC/Transfer/QRIS), bank account, proof reference
    - Implement EDC-specific validation (bank name required, proof reference ≥ 10 chars)
    - Implement payment amount vs outstanding balance validation
    - Implement `savePayment()` to tb_bayar_tagihan with auto-captured timestamp and nokend
    - Create `lib/presentation/payment/payment_view.dart`
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9_

  - [x]* 8.2 Write property test for payment amount validation
    - **Property 9: Payment amount validation**
    - Create `test/presentation/payment/payment_controller_test.dart`
    - Generate random payment amounts and outstanding balances
    - Assert validation rejects when amount ≠ outstanding, passes when equal
    - **Validates: Requirements 4.5**

- [x] 9. Feature Module: Billing
  - [x] 9.1 Implement Billing module (binding + controller + view)
    - Create `lib/presentation/billing/billing_binding.dart`
    - Create `lib/presentation/billing/billing_controller.dart`
    - Implement `loadOutstandingInvoices()` filtered by kelilingan route, sorted by customer name
    - Implement invoice detail display (nota, date, customer, amounts, balance)
    - Implement recap view grouped by customer and payment status
    - Implement `navigateToPayment()` with pre-filled invoice data
    - Handle empty state when no outstanding invoices
    - Create `lib/presentation/billing/billing_view.dart`
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6_

- [x] 10. Feature Module: PKB (Customer Registration)
  - [x] 10.1 Implement PKB module (binding + controller + view)
    - Create `lib/presentation/pkb/pkb_binding.dart`
    - Create `lib/presentation/pkb/pkb_controller.dart`
    - Implement form with all fields: name (30 chars), shop name (30 chars), KTP/NIK, NPWP, addresses (50 chars), RT/RW/kelurahan/kecamatan/kab-kota, phone numbers, cara bayar, GPS
    - Implement `validatePkb()` with mandatory field checks and phone symbol validation
    - Implement `generatePkbNumber()` format: PKB + YY + MM + 4-digit seq + kelilingan + kota
    - Implement `generateCustomerId()`
    - Implement save to tb_pkb with sync status "0"
    - Implement GPS capture via LocationService (allow empty if unavailable)
    - Implement recap view with sync status indication
    - Implement full-screen detail view
    - Create `lib/presentation/pkb/pkb_view.dart` (entry, recap, detail views)
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8, 6.9_

  - [x]* 10.2 Write property test for PKB number generation format
    - **Property 8 (partial): Generated identifier format — PKB number**
    - Add to `test/validation/id_generation_property_test.dart`
    - Generate random valid dates, sequence numbers, kelilingan codes, kota codes
    - Assert format matches "PKB" + YY + MM + 4-digit-seq + kelilingan + kota
    - **Validates: Requirements 6.4**

- [x] 11. Feature Module: Gift
  - [x] 11.1 Implement Gift module (binding + controller + view)
    - Create `lib/presentation/gift/gift_binding.dart`
    - Create `lib/presentation/gift/gift_controller.dart`
    - Implement customer selection and gift item addition with qty (min 1)
    - Implement validation (customer required, at least one item with qty > 0)
    - Implement save with timestamp, Sales_Rep ID, pending sync status
    - Implement recap view grouped by customer for current date
    - Implement full-screen detail view
    - Create `lib/presentation/gift/gift_view.dart`
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6_

- [x] 12. Feature Module: Competitor
  - [x] 12.1 Implement Competitor module (binding + controller + view)
    - Create `lib/presentation/competitor/competitor_binding.dart`
    - Create `lib/presentation/competitor/competitor_controller.dart`
    - Implement customer selection, product name (100 chars), price (0-999999999), qty (0-99999)
    - Implement validation (product name and price required)
    - Implement save with customer ref, date, Sales_Rep ID, pending sync
    - Implement recap view for current date
    - Implement full-screen detail view
    - Create `lib/presentation/competitor/competitor_view.dart`
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6_

- [x] 13. Feature Module: Rider Cost
  - [x] 13.1 Implement Rider Cost module (binding + controller + view)
    - Create `lib/presentation/rider_cost/rider_cost_binding.dart`
    - Create `lib/presentation/rider_cost/rider_cost_controller.dart`
    - Implement cost type selection (BBM, PARKIR, TIMBANGAN, UANG MAKAN, MAINTENANCE, LAINNYA)
    - Implement amount input (1-999999999), payment method (TUNAI/FLASH), notes (200 chars)
    - Implement validation (cost type required, amount > 0)
    - Implement `calculateTotal()` as sum of all item nominals
    - Implement `lockEntry()` with kunci_at timestamp, prevent modifications when locked
    - Implement save to tb_biaya_rider + tb_biaya_rider_rinci
    - Implement full-screen detail view with all line items and total
    - Create `lib/presentation/rider_cost/rider_cost_view.dart`
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7, 9.8_

  - [x]* 13.2 Write property test for rider cost running total
    - **Property 6: Rider cost running total invariant**
    - Create `test/presentation/rider_cost/rider_cost_controller_test.dart`
    - Generate random lists of cost items with positive nominal values
    - Assert running total equals arithmetic sum of all item nominals
    - **Validates: Requirements 9.3**

- [x] 14. Checkpoint - Core feature modules (Attendance through Rider Cost)
  - Ensure all tests pass, ask the user if questions arise.

- [x] 15. Feature Module: Visit
  - [x] 15.1 Implement Visit module (binding + controller + view)
    - Create `lib/presentation/visit/visit_binding.dart`
    - Create `lib/presentation/visit/visit_controller.dart`
    - Implement `loadVisitSchedule()` showing customers for current date/kelilingan/nokend
    - Implement `saveVisitChange()` storing to tb_ubahkunjung with date, nokend, nopkh, keterangan, sales, statsync='0'
    - Implement validation (keterangan required)
    - Implement `saveVisitDetail()` storing per-product records to tb_ubahkunjung_detail
    - Record cetakjam timestamp in ISO 8601 format
    - Create `lib/presentation/visit/visit_view.dart`
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6_

- [x] 16. Feature Module: Target
  - [x] 16.1 Implement Target module (binding + controller + view)
    - Create `lib/presentation/target/target_binding.dart`
    - Create `lib/presentation/target/target_controller.dart`
    - Implement `loadTargets()` displaying global metrics (poin, 2in1, 3in1, OA, EC, NOO)
    - Implement tabbed views: Global detail, Category points, Product points, Customer
    - Implement month/year filter with `filterByPeriod()`
    - Implement product-level filter by sub-category (Global, 2in1, 3in1)
    - Implement target data update from server sync
    - Handle server failure with error message
    - Create `lib/presentation/target/target_view.dart`
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7, 11.8_

- [x] 17. Feature Module: Report
  - [x] 17.1 Implement Report module (binding + controller + view)
    - Create `lib/presentation/report/report_binding.dart`
    - Create `lib/presentation/report/report_controller.dart`
    - Implement points report (area, customer, date, product, qty, points)
    - Implement sales order report (order date, number, area, customer, product, qty, price, points, delivery info)
    - Implement date range filter with 2-month max constraint
    - Implement area and customer filters
    - Implement `validateDateRange()` (start ≤ end, max 2 months difference)
    - Fetch from server via ApiProvider; show error if offline
    - Handle empty results
    - Create `lib/presentation/report/report_view.dart`
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7_

  - [x]* 17.2 Write property test for date range validation
    - **Property 11: Date range constraint for reports**
    - Create `test/presentation/report/report_controller_test.dart`
    - Generate random start/end date pairs
    - Assert validation accepts iff start ≤ end AND difference ≤ 2 months
    - **Validates: Requirements 12.3**

- [x] 18. Feature Module: Calculator
  - [x] 18.1 Implement Calculator module (binding + controller + view)
    - Create `lib/presentation/calculator/calculator_binding.dart`
    - Create `lib/presentation/calculator/calculator_controller.dart`
    - Implement customer and product selection (reuse sales order interface pattern)
    - Implement `addProduct()` with line-item total calculation: (qty × unit price) + (pcs × per-piece price)
    - Implement `recalculateTotals()` for discounts, bruto, netto, points (within 1 second)
    - Implement `saveEstimate()` to tb_calc + tb_calc_detail (upsert by nota number)
    - Implement zero-qty removal (both dus=0 and pcs=0 removes item)
    - Implement `convertToSalesOrder()` creating new order pre-populated from estimate
    - Implement recap view showing estimates for current date
    - Create `lib/presentation/calculator/calculator_view.dart`
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7_

  - [x]* 18.2 Write property test for calculator line-item total
    - **Property 5: Calculator line-item total formula**
    - Create `test/presentation/calculator/calculator_controller_test.dart`
    - Generate random qty, pcs, unit price, isipeti values
    - Assert line-item total equals `(qty * isipeti + pcs) * unitPrice`
    - **Validates: Requirements 13.2**

- [x] 19. Feature Module: Scanner
  - [x] 19.1 Implement Scanner module (binding + controller + view)
    - Create `lib/presentation/scanner/scanner_binding.dart`
    - Create `lib/presentation/scanner/scanner_controller.dart`
    - Implement camera opening with barcode overlay using `mobile_scanner` (within 3 seconds)
    - Support Code128, EAN-13, QR code formats
    - Implement `onBarcodeDetected()` decoding value and returning to caller
    - Implement `lookupProduct()` matching barcode against local DB
    - Handle camera unavailable/permission denied with error message
    - Handle manual dismiss without scan
    - Handle barcode not matching any product with "not found" message
    - Create `lib/presentation/scanner/scanner_view.dart`
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7_

- [x] 20. Feature Module: Stock Loading
  - [x] 20.1 Implement Stock Loading module (binding + controller + view)
    - Create `lib/presentation/stock_loading/stock_loading_binding.dart`
    - Create `lib/presentation/stock_loading/stock_loading_controller.dart`
    - Implement date selection, area name input (100 chars), product line addition (dus/pcs)
    - Implement `calculateTonage()` formula: `(dus + pcs / isipeti) * tonagePerDus`
    - Implement `generateNotaNumber()` format: "LPMB/{branch_code}/{date}{kelilingan}"
    - Implement save to DatabaseHelper with all fields
    - Implement zero-qty removal (both dus=0 and pcs=0 removes product)
    - Handle server rejection with error message display
    - Handle server confirmation with sync status update
    - Create `lib/presentation/stock_loading/stock_loading_view.dart`
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7_

  - [x]* 20.2 Write property test for stock loading tonage calculation
    - **Property 12: Stock loading tonage calculation**
    - Create `test/presentation/stock_loading/stock_loading_controller_test.dart`
    - Generate random dus, pcs, tonagePerDus, isipeti values
    - Assert tonage equals `(dus + pcs / isipeti) * tonagePerDus`
    - **Validates: Requirements 15.2**

  - [x]* 20.3 Write property test for stock loading nota format
    - **Property 8 (partial): Generated identifier format — stock loading nota**
    - Add to `test/validation/id_generation_property_test.dart`
    - Generate random branch codes, dates, kelilingan codes
    - Assert format matches "LPMB/{branch}/{date}{kelilingan}"
    - **Validates: Requirements 15.3**

- [x] 21. Feature Module: Average Purchase
  - [x] 21.1 Implement Average Purchase module (binding + controller + view)
    - Create `lib/presentation/average_purchase/average_purchase_binding.dart`
    - Create `lib/presentation/average_purchase/average_purchase_controller.dart`
    - Implement daerah selector filtering customer list
    - Implement `fetchHistory()` from server via ApiProvider
    - Display product ID, last purchase date, total qty, avg qty per product
    - Implement loading indicator during fetch
    - Handle empty results and server errors
    - Implement `sortBy()` for product ID and last purchase date (asc/desc)
    - Create `lib/presentation/average_purchase/average_purchase_view.dart`
    - _Requirements: 16.1, 16.2, 16.3, 16.4, 16.5, 16.6_

- [x] 22. Feature Module: Route Time
  - [x] 22.1 Implement Route Time module (binding + controller + view)
    - Create `lib/presentation/route_time/route_time_binding.dart`
    - Create `lib/presentation/route_time/route_time_controller.dart`
    - Implement `startRoute()` recording start timestamp (HH:mm) and vehicle selection
    - Implement `endRoute()` recording end timestamp; reject if no start recorded
    - Implement `hasActiveRoute()` check; prevent new start if existing route not ended
    - Implement `saveRouteTime()` to tb_sales_rekap with vehicle, fuel type, fuel cost, payment method, branch
    - Create `lib/presentation/route_time/route_time_view.dart`
    - _Requirements: 17.1, 17.2, 17.3, 17.4, 17.5_

- [x] 23. Feature Module: Sync
  - [x] 23.1 Implement Sync module (binding + controller + view)
    - Create `lib/presentation/sync/sync_binding.dart`
    - Create `lib/presentation/sync/sync_controller.dart`
    - Implement `startFullSync()` orchestrating download then upload sequence
    - Download order: Sales Setting → Daerah → Customer → Produk → Diskon → Kelilingan → Kendaraan → Bank Cust → Bank Jual → Confirm Sampel
    - Upload order: Orders → Samples → Payments → Attendance → PKB → Gifts → Competitor → Rider Costs → Visit Changes → Stock Loading → Route Time
    - Implement progress display (current step name + completed/total count)
    - Implement per-step error handling (log error, skip step, continue)
    - Implement 30-second timeout per step
    - Implement summary display showing each step result
    - Disable navigation/back during sync
    - Check connectivity before starting; show error if offline
    - Create `lib/presentation/sync/sync_view.dart`
    - _Requirements: 18.1, 18.2, 18.3, 18.4, 18.5, 18.6, 18.7, 18.8, 18.9_

- [x] 24. Feature Module: Settings
  - [x] 24.1 Implement Settings module (binding + controller + view)
    - Create `lib/presentation/settings/settings_binding.dart`
    - Create `lib/presentation/settings/settings_controller.dart`
    - Implement `loadSettings()` from tb_setting via DatabaseHelper
    - Display server address, port, device ID (no_hp)
    - Implement `validateAddress()` — valid IPv4 or hostname
    - Implement `validatePort()` — numeric 1-65535
    - Implement `saveSettings()` persisting to tb_setting and updating ApiProvider base URL
    - Handle save failures with error message
    - Create `lib/presentation/settings/settings_view.dart`
    - _Requirements: 19.1, 19.2, 19.3, 19.4, 19.5, 19.6_

  - [x]* 24.2 Write property test for settings input validation
    - **Property 10: Settings input validation**
    - Create `test/presentation/settings/settings_controller_test.dart`
    - Generate random strings; assert correct acceptance/rejection for IPv4, hostname, port
    - **Validates: Requirements 19.3, 19.4**

- [x] 25. Feature Module: Update
  - [x] 25.1 Implement Update module (binding + controller + view)
    - Create `lib/presentation/update/update_binding.dart`
    - Create `lib/presentation/update/update_controller.dart`
    - Implement `checkForUpdate()` querying server for newer version
    - Implement `downloadAndInstall()` using Dio with 300-second timeout
    - Display download progress as percentage (updated every 2 seconds)
    - Implement retry logic (up to 3 attempts on failure)
    - Check storage space before download
    - Initiate Android package installer on success
    - Create `lib/presentation/update/update_view.dart`
    - _Requirements: 20.1, 20.2, 20.3, 20.4, 20.5_

- [x] 26. Checkpoint - All feature modules complete
  - Ensure all tests pass, ask the user if questions arise.

- [x] 27. Validation Property Tests
  - [x]* 27.1 Write property test for required field validation
    - **Property 7: Required field validation rejects incomplete records**
    - Create `test/validation/required_fields_property_test.dart`
    - Generate records with randomly empty/zero mandatory fields for: sample, marketing sample, gift, competitor, rider cost, visit change
    - Assert validate function returns false and identifies missing fields
    - **Validates: Requirements 2.3, 3.6, 7.3, 8.6, 9.2, 10.3**

- [x] 28. Route Registration and Navigation Wiring
  - [x] 28.1 Register all new routes in AppRoutes and AppPages
    - Add route constants for all 20+ new modules
    - Register GetPage entries with corresponding bindings
    - Wire Dashboard navigation to new module routes
    - _Requirements: All modules_

  - [x] 28.2 Wire cross-module navigation
    - Billing → Payment (pre-filled invoice data)
    - Calculator → Sales Order (conversion)
    - Scanner → calling module (barcode value return)
    - Dashboard → all modules
    - _Requirements: 5.4, 13.6, 14.5_

- [x] 29. Testing Framework Setup and Integration Tests
  - [x]* 29.1 Add testing dependencies to pubspec.yaml
    - Add `glados: ^1.1.1` for property-based testing
    - Add `mockito: ^5.4.4` for mocking
    - Add `build_runner: ^2.4.8` for code generation
    - _Requirements: All_

  - [x]* 29.2 Write integration tests for sync module
    - Create `test/integration/sync_module_test.dart`
    - Test full sync orchestration with mocked ApiProvider
    - Test step failure recovery (skip and continue)
    - Test timeout handling
    - _Requirements: 18.1, 18.2, 18.4, 18.9_

- [x] 30. Final Checkpoint - Full migration complete
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties from the design document
- Unit tests validate specific examples and edge cases
- The architecture follows the existing GetX pattern: binding + controller + view per module
- All modules are offline-first: save locally with statusSync='0', upload when connected
- Services are initialized at app startup in dependency order

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1", "1.3", "1.4", "1.6"] },
    { "id": 1, "tasks": ["1.2", "1.5", "1.7", "2.1"] },
    { "id": 2, "tasks": ["1.8", "2.2", "2.3", "2.4"] },
    { "id": 3, "tasks": ["3.1", "3.2", "3.3", "3.4", "3.5"] },
    { "id": 4, "tasks": ["5.1", "6.1", "7.1", "11.1", "12.1"] },
    { "id": 5, "tasks": ["6.2", "8.1", "9.1", "10.1", "13.1"] },
    { "id": 6, "tasks": ["8.2", "10.2", "13.2", "15.1", "16.1"] },
    { "id": 7, "tasks": ["17.1", "18.1", "19.1", "20.1", "21.1", "22.1"] },
    { "id": 8, "tasks": ["17.2", "18.2", "20.2", "20.3", "24.1", "25.1"] },
    { "id": 9, "tasks": ["23.1", "24.2", "27.1"] },
    { "id": 10, "tasks": ["28.1", "29.1"] },
    { "id": 11, "tasks": ["28.2", "29.2"] }
  ]
}
```

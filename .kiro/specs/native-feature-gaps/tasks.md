# Implementation Plan: Native Feature Gaps

## Overview

This plan implements 12 major functionality gaps between the native Android Java app and the Flutter migration. The approach creates a service layer with dedicated service classes, extends the existing SalesOrderEntryController, adds new database tables and Dart models, and wires everything together through GetX dependency injection. Implementation proceeds from infrastructure (DB tables, models) through individual services to final integration and wiring.

## Tasks

- [x] 1. Database schema and model foundations
  - [x] 1.1 Add new database tables to DatabaseHelper
    - Add `tb_kunci_harga`, `tb_lembar_kelilingan`, and `tb_promo_harga_track` CREATE TABLE statements to DatabaseHelper
    - Add migration logic for existing installs (onUpgrade)
    - _Requirements: 1.5, 2.3, 12.6_

  - [x] 1.2 Create Dart model classes
    - Create `KunciHargaEntry`, `LembarKelilinganEntry`, `DiskonAkumulasiResult`, `SelisihEntry`, `PromoHargaTrack` model classes
    - Include `fromMap()`, `toMap()` serialization methods for each model
    - Place in `lib/data/models/` directory following existing project conventions
    - _Requirements: 1.5, 2.3, 4.2, 7.1, 12.6_

  - [ ]* 1.3 Write property test for model round-trip consistency
    - **Property 11: Crashlytics per-item key format consistency**
    - **Validates: Requirements 10.5**
    - Use glados to generate random item data and verify format→parse round trip

- [x] 2. KunciHargaService implementation
  - [x] 2.1 Implement KunciHargaService class
    - Create `lib/services/kunci_harga_service.dart` extending GetxService
    - Implement `fetchKunciHarga(customerId)` calling getKunciHargaCust API with fallback to local cache
    - Implement `isLocked(productId, customerId)` and `getLockedPrice(productId, customerId)`
    - Implement `postKunciHarga(customerId, productId, price)` calling postKunciHargaCust API
    - Handle product-not-found case by skipping entry and logging via CrashReporter
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7_

  - [ ]* 2.2 Write property test for price lock enforcement
    - **Property 1: Price lock enforcement is total**
    - **Validates: Requirements 1.2, 1.3**
    - Use glados to generate random jenis_harga values, harga_lama toggles, and promo states; verify locked price always wins

- [x] 3. LembarKelilinganService implementation
  - [x] 3.1 Implement LembarKelilinganService class
    - Create `lib/services/lembar_kelilingan_service.dart` extending GetxService
    - Implement `fetchLembarKelilingan(tanggal, noKendaraan)` calling getListLembarKelilingan API
    - Implement `getCategorizedEntries()` returning entries grouped by Terjual, BS_Naik, BS_Turun
    - Implement `getSummaryTotals()` with running totals per category
    - Implement `getUnmatchedEntries()` for entries not matched to nota records
    - Persist API data to tb_lembar_kelilingan and handle offline fallback
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7_

  - [ ]* 3.2 Write property test for route sheet categorization
    - **Property 2: Route sheet categorization is exhaustive and exclusive**
    - **Validates: Requirements 2.2, 2.7**
    - Use glados to generate random entry lists; verify exhaustive + exclusive classification and total count invariant

- [x] 4. PaymentBottomSheet implementation
  - [x] 4.1 Implement PaymentBottomSheetController
    - Create `lib/presentation/sales_order/payment_bottom_sheet_controller.dart` extending GetxController
    - Implement dual payment method selection with observable state (paymentMethod1, paymentMethod2, amounts, selectedBank, buktiRef)
    - Implement `validateSplitPayment()` ensuring sum equals transaction total
    - Implement `getPaymentData()` returning structured payment map for order save
    - Implement `validateDetailVsHeader(cartItems, orderHeaderBruto, headerDiskon)` method that:
      - Calculates `sumJumlahDetail` (sum of all cart item jumlah values)
      - Calculates `sumDiskonDetail` (sum of all cart item diskon values)
      - Compares `sumJumlahDetail != orderHeaderBruto` → `mismatchJumlah`
      - Compares `(sumDiskonDetail - headerDiskon).abs() > 0.01` → `mismatchDiskon`
      - Detects per-row mismatch (individual item jumlah != qty × harga) → `hasRowMismatch`
      - Returns combined `mismatch = mismatchJumlah || mismatchDiskon || hasRowMismatch`
    - Expose `hasMismatchPembayaran` observable flag controlling button enable/disable state
    - _Requirements: 3.2, 3.3, 3.5, 3.6_

  - [x] 4.2 Implement PaymentBottomSheet widget
    - Create `lib/presentation/sales_order/widgets/payment_bottom_sheet.dart`
    - Build modal bottom sheet UI with method selectors, amount fields, bank dropdown (from tb_bank_cust), bukti reference field
    - Display real-time remaining balance calculation
    - Handle EDC selection showing bank dropdown, Tunai selection hiding bank fields
    - Handle dismiss without confirming (return to cart without saving)
    - Build confirmation table (tableKonfirmasi) showing per-item detail rows with columns: produk, qty, harga, jumlah, diskon
    - Display "Total Rinci" row showing `sumJumlahDetail` and `sumDiskonDetail`
    - Display "Total Header" row showing `orderHeaderBruto` and `headerDiskon`
    - When `hasMismatchPembayaran == true`:
      - Show a warning container with red text indicating mismatch between detail and header totals
      - Disable "Simpan" (Save) button with grayed-out style (opacity 0.7)
      - Disable "Cetak Nota Harus Bayar" button with grayed-out style (opacity 0.7)
    - When `hasMismatchPembayaran == false`:
      - Enable both buttons normally with full opacity
    - _Requirements: 3.1, 3.4, 3.5, 3.7_

  - [ ]* 4.3 Write property test for split payment validation
    - **Property 3: Split payment sum equals transaction total**
    - **Validates: Requirements 3.3, 3.5**
    - Use glados to generate random dual-amount pairs; verify validation rejects non-matching sums

- [x] 5. DiskonAkumulasiService implementation
  - [x] 5.1 Implement DiskonAkumulasiService class
    - Create `lib/services/diskon_akumulasi_service.dart` extending GetxService
    - Implement `fetchDiskonAkumulasi(customerId)` calling hitDiskonAkumulasi API
    - Implement cooldown enforcement (5-10s) with observable `isOnCooldown` and `cooldownRemaining`
    - Implement `applyDiscount(currentTotal, nominalPakai)` returning T - N
    - Parse breakdown: totalPoin, nominalTransaksi, nominalDiskon, nominalPakai, sisa
    - Handle API failure by showing error and retaining previous total
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.7_

  - [ ]* 5.2 Write property test for cooldown enforcement
    - **Property 4: Diskon akumulasi cooldown enforcement**
    - **Validates: Requirements 4.4, 4.5**
    - Use glados to generate random timestamp sequences; verify consecutive calls within window are rejected

  - [ ]* 5.3 Write property test for discount arithmetic
    - **Property 5: Discount application preserves invariant**
    - **Validates: Requirements 4.3**
    - Use glados to generate random (total, nominalPakai) pairs; verify T - N result

- [x] 6. Checkpoint - Core services complete
  - Ensure all tests pass, ask the user if questions arise.

- [x] 7. SelisihManager implementation
  - [x] 7.1 Implement SelisihManager class
    - Create `lib/services/selisih_manager.dart` extending GetxService
    - Implement `calculateSelisih(iPcsisi, iPcsturun)` returning difference
    - Implement `getDiscrepancies(tanggal, noKendaraan)` returning products with non-zero discrepancy
    - Implement `createCorrectionOrder(originalNonota, productId)` with sNonotaSelisih linkage
    - Implement `hasCorrectionOrder(originalNonota, productId)` duplicate prevention
    - Implement `fetchDetail(productId, noKendaraan)` calling ambilBarangTurunDetail API with local fallback
    - Handle cancellation: clear selisih entries and restore original discrepancy state
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

  - [ ]* 7.2 Write property test for selisih calculation
    - **Property 6: Selisih calculation correctness**
    - **Validates: Requirements 7.1**
    - Use glados to generate random (iPcsisi, iPcsturun) pairs; verify difference

  - [ ]* 7.3 Write property test for correction order uniqueness
    - **Property 7: Selisih correction order uniqueness**
    - **Validates: Requirements 7.6**
    - Use glados to generate random duplicate creation attempts; verify only first succeeds

- [x] 8. PromoPoinService implementation
  - [x] 8.1 Implement PromoPoinService class
    - Create `lib/services/promo_poin_service.dart` extending GetxService
    - Implement `syncFromServer()` comparing server records against local PromoPoinTable
    - Implement `getPoinProduk(productId)` returning poin value
    - Implement `isPoinTanggalValid(productId, transactionDate)` for date range validation
    - Implement `getPoinSatuan(productId)` returning unit type (per peti, per pcs)
    - Implement `getRemainingQuota(productId)` with zero-quota disabling behavior
    - Handle sync failure by using local cache with staleness timestamp
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7_

  - [ ]* 8.2 Write property test for promo poin date validity
    - **Property 8: Promo poin date validity is a range check**
    - **Validates: Requirements 9.4**
    - Use glados to generate random dates and promo periods; verify correct inclusion/exclusion

  - [ ]* 8.3 Write property test for quota zero check
    - **Property 9: Promo poin quota zero disables selection**
    - **Validates: Requirements 9.6**
    - Use glados to generate promo records with zero quota; verify disabled state

- [x] 9. PromoHargaSyncService implementation
  - [x] 9.1 Implement PromoHargaSyncService class
    - Create `lib/services/promo_harga_sync_service.dart` extending GetxService
    - Implement `getPromoQtyAcrossRoutes(custId, productId, date)` querying local order records across kelilingan
    - Implement `getRemainingPromoQty(promoLimit, totalClaimed)` determining remaining eligibility
    - Implement `recalculateOnCancellation(custId, productId, date)` restoring quota on cancellation
    - Implement `isDataStale(sessionStart)` checking data freshness
    - Store cross-route tracking in tb_promo_harga_track
    - Display staleness warning when data is stale
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7_

  - [ ]* 9.2 Write property test for cross-route additive total
    - **Property 13: Promo harga cross-route total is additive**
    - **Validates: Requirements 12.1, 12.3**
    - Use glados to generate multi-kelilingan promo quantities; verify sum and excess pricing

  - [ ]* 9.3 Write property test for cancellation recalculation
    - **Property 14: Promo quota recalculation on cancellation**
    - **Validates: Requirements 12.5**
    - Use glados to generate cancel scenarios; verify quota restoration

- [x] 10. Checkpoint - All services implemented
  - Ensure all tests pass, ask the user if questions arise.

- [x] 11. CrashReporter per-item logging extension
  - [x] 11.1 Implement CrashReporter extension for SO logging
    - Create extension method `logOrderContext` on CrashReporter
    - Log per-product custom keys (barang_0, barang_1, ...) with harga, qty, poin formatted with consistent delimiter
    - Log summary keys: total_barang, sub_total, total, metode_bayar
    - Implement 50-item truncation with `barang_truncated = true` indicator
    - Catch and swallow any logging exceptions silently
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7_

  - [ ]* 11.2 Write property test for truncation logic
    - **Property 10: Crashlytics per-item logging truncation**
    - **Validates: Requirements 10.6**
    - Use glados to generate carts with 0..100 items; verify correct key count and truncation flag

- [x] 12. Network offline guards integration
  - [x] 12.1 Implement offline guards in SalesOrderEntryController
    - Subscribe to NetworkMonitor connectivity state on init
    - Maintain `isOfflineMode` observable state
    - Disable sync-dependent operations when offline (price lock sync, discount status, promo poin sync)
    - Disable EDC/Transfer/QRIS payment methods when offline, allow only Tunai
    - Disable order cancellation requiring server confirmation when offline
    - Re-enable features on connectivity restoration
    - Respect user explicit offline mode from shared_preferences
    - Show persistent "Mode Offline aktif" indicator in UI
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7_

  - [ ]* 12.2 Write property test for offline guard
    - **Property 12: Offline guard disables network-dependent operations**
    - **Validates: Requirements 11.3, 11.4, 11.7**
    - Use glados to generate random connectivity states; verify feature availability matches

- [x] 13. Discount status check integration
  - [x] 13.1 Implement checkDiskonStatus in SalesOrderEntryController
    - Call checkDiskonStatus API on controller init with current date
    - Implement 10-minute throttle between consecutive API calls for same date
    - Cache result locally with same-day expiry
    - Set `isDiskonAkumulasiActive` flag based on API response
    - Default to false on API failure with no cache
    - Hide/show accumulated discount UI based on flag
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7_

  - [ ]* 13.2 Write property test for throttle enforcement
    - **Property 15: Discount status check throttle enforcement**
    - **Validates: Requirements 8.2, 8.4**
    - Use glados to generate timestamp pairs within/outside 10-min window; verify caching behavior

- [x] 14. Print integration in SalesOrderEntryController
  - [x] 14.1 Implement print invocation logic
    - Add `_printAfterSave(type, data)` method reading PRINT_SO/PRINT_NOTA from shared_preferences
    - Add concurrency guard: queue print requests when one is in progress
    - Add `_reprintLastOrder()` method for reprint functionality
    - Increment `jmlcetak` counter in local DB after successful print
    - Handle PrintService connection failure with retry/skip dialog
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7_

- [x] 15. Barcode scan deep integration
  - [x] 15.1 Implement scan integration in SalesOrderEntryController
    - Add `isFromScan` and `isScanCust` observable flags
    - Implement `startScan({forCustomer})` invoking ScannerController
    - Implement `_handleScanResult(barcode)` resolving to product or customer based on mode
    - Implement `_buildScanContext()` capturing current form state for round-trip
    - Implement `_restoreFromScanContext(context)` restoring form state after scan
    - Handle unresolved barcode with "item not found" message
    - Support auto-print after scan when enabled
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [x] 16. Checkpoint - All extensions integrated
  - Ensure all tests pass, ask the user if questions arise.

- [x] 17. Wire services into SalesOrderEntryController
  - [x] 17.1 Register services in GetX dependency injection
    - Register all new services (KunciHargaService, LembarKelilinganService, DiskonAkumulasiService, PromoPoinService, PromoHargaSyncService, SelisihManager) via `Get.put()` / `Get.lazyPut()` in app bindings
    - Wire `Get.find()` calls in SalesOrderEntryController onInit
    - Integrate PaymentBottomSheet invocation on checkout tap
    - Wire CrashReporter logOrderContext call before database save
    - Connect Diskon Akumulasi UI visibility to `isDiskonAkumulasiActive` and `isFiturAkumulasiAktif` feature flag
    - Ensure `validateDetailVsHeader()` is invoked before enabling payment confirmation in PaymentBottomSheet:
      - Retrieve header bruto from `rekapOrderTable.getDataOrder` (for SO) or `rekapNotaTable.getDataNota` (for Nota)
      - Retrieve `headerDiskon` from `dTotalDiskonHeader`
      - Call `PaymentBottomSheetController.validateDetailVsHeader(cartItems, headerBruto, headerDiskon)`
      - Observe `hasMismatchPembayaran` to gate the Save/Print buttons
    - _Requirements: 1.1, 3.1, 3.3, 4.6, 8.5, 8.6, 10.4_

  - [x] 17.2 Create LembarKelilinganView and SelisihView screens
    - Create `lib/presentation/lembar_kelilingan/lembar_kelilingan_view.dart` showing categorized route sheet data
    - Create `lib/presentation/selisih/selisih_view.dart` showing discrepancy list with correction order actions
    - Wire navigation from appropriate entry points
    - _Requirements: 2.2, 2.5, 2.7, 7.2, 7.3_

- [x] 18. Final checkpoint - Full integration verified
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties using the `glados` library (already in dev_dependencies)
- Unit tests validate specific examples and edge cases
- All services use GetX dependency injection (`Get.put()` / `Get.find()`) for non-breaking integration
- Offline-first pattern: all services fall back to locally cached data when network is unavailable
- The existing infrastructure (ApiProvider, DatabaseHelper, PrintService, ScannerController, NetworkMonitor, CrashReporter) is already in place — these tasks wire them into business logic
- **Payment confirmation mismatch detection**: The PaymentBottomSheet includes a detail-vs-header validation step (matching native `tableKonfirmasi` behavior). Before confirming, the system compares per-item detail sums against order header bruto and header diskon. A tolerance of 0.01 is applied for diskon comparison to account for rounding. When a mismatch is detected, Save and Print buttons are disabled to prevent incorrect payment confirmation.

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1", "1.2"] },
    { "id": 1, "tasks": ["1.3", "2.1", "3.1", "4.1", "5.1"] },
    { "id": 2, "tasks": ["2.2", "3.2", "4.2", "4.3", "5.2", "5.3"] },
    { "id": 3, "tasks": ["7.1", "8.1", "9.1", "11.1"] },
    { "id": 4, "tasks": ["7.2", "7.3", "8.2", "8.3", "9.2", "9.3", "11.2"] },
    { "id": 5, "tasks": ["12.1", "13.1", "14.1", "15.1"] },
    { "id": 6, "tasks": ["12.2", "13.2"] },
    { "id": 7, "tasks": ["17.1", "17.2"] }
  ]
}
```

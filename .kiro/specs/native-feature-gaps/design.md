# Design Document: Native Feature Gaps

## Overview

This design closes 12 major functionality gaps between the native Android Java implementation and the Flutter migration. The Flutter app already has base infrastructure (GetX, SQLite, shared_preferences, ApiProvider, NetworkMonitor, PrintService, ScannerController, CrashReporter) but these services are not wired into business logic flows.

The approach introduces a **service layer** between the existing `SalesOrderEntryController` and the infrastructure. Each gap is addressed by a dedicated service or manager class registered via GetX dependency injection. Services interact with `ApiProvider` for network calls, `DatabaseHelper` for local persistence, and expose reactive state consumed by controllers and views.

### Design Rationale

- **Service-per-concern**: Each of the 12 gaps maps to a service/manager class to maintain single responsibility and testability.
- **Offline-first**: All services fall back to locally cached data when network is unavailable, consistent with the native app behavior.
- **Non-breaking integration**: New services are injected into the existing `SalesOrderEntryController` via GetX `Get.find()` / `Get.put()` rather than modifying constructor signatures.
- **Throttle & cooldown patterns**: Server-heavy calls (discount status, diskon akumulasi) use time-based guards to prevent abuse, matching native timing.

## Architecture

```mermaid
graph TD
    subgraph Presentation
        SOEC[SalesOrderEntryController]
        PBS[PaymentBottomSheet Widget]
        LKV[LembarKelilinganView]
        STV[SelisihView]
    end

    subgraph Services
        KHS[KunciHargaService]
        LKS[LembarKelilinganService]
        DAS[DiskonAkumulasiService]
        PPS[PromoPoinService]
        PHS[PromoHargaSyncService]
        SM[SelisihManager]
    end

    subgraph Infrastructure
        API[ApiProvider]
        DB[DatabaseHelper]
        PM[PrintService]
        SC[ScannerController]
        NM[NetworkMonitor]
        CR[CrashReporter]
        SP[SharedPreferences]
    end

    SOEC --> KHS
    SOEC --> DAS
    SOEC --> PPS
    SOEC --> PHS
    SOEC --> SM
    SOEC --> PBS
    SOEC --> PM
    SOEC --> SC
    SOEC --> NM
    SOEC --> CR

    LKV --> LKS

    KHS --> API
    KHS --> DB
    KHS --> CR
    LKS --> API
    LKS --> DB
    DAS --> API
    PPS --> API
    PPS --> DB
    PHS --> DB
    SM --> API
    SM --> DB

    SOEC --> SP
    SOEC --> DB
    SOEC --> API
```

### Flow Sequence: Sales Order Entry with Feature Gaps

```mermaid
sequenceDiagram
    participant User
    participant SOEC as SalesOrderEntryController
    participant NM as NetworkMonitor
    participant KHS as KunciHargaService
    participant PPS as PromoPoinService
    participant DAS as DiskonAkumulasiService
    participant PHS as PromoHargaSyncService
    participant CR as CrashReporter
    participant PM as PrintService
    participant PBS as PaymentBottomSheet

    User->>SOEC: Open SO Entry
    SOEC->>NM: Subscribe connectivity
    SOEC->>SOEC: checkDiskonStatus (throttled)
    SOEC->>KHS: fetchKunciHarga(customerId)
    KHS-->>SOEC: price lock entries
    User->>SOEC: Select product
    SOEC->>PPS: getPoinProduk(productId)
    SOEC->>PHS: getPromoQtyAcrossRoutes(custId, prodId, date)
    PHS-->>SOEC: remaining promo quota
    User->>SOEC: Tap Checkout
    SOEC->>PBS: show()
    PBS-->>SOEC: payment confirmed
    SOEC->>CR: logPerItemKeys(cartItems)
    SOEC->>DB: saveOrder()
    SOEC->>PM: printDocument(SO)
```

## Components and Interfaces

### 1. KunciHargaService

```dart
class KunciHargaService extends GetxService {
  /// Fetches price locks from API, falls back to local cache.
  Future<void> fetchKunciHarga(String customerId);

  /// Checks if a specific product-customer pair has an active lock.
  bool isLocked(String productId, String customerId);

  /// Returns the locked price, or null if not locked.
  int? getLockedPrice(String productId, String customerId);

  /// Posts a price lock change to the server.
  Future<bool> postKunciHarga(String customerId, String productId, int price);
}
```

### 2. LembarKelilinganService

```dart
class LembarKelilinganService extends GetxService {
  /// Fetches route sheet entries from API for date + vehicle.
  Future<void> fetchLembarKelilingan(String tanggal, String noKendaraan);

  /// Returns categorized entries: Terjual, BS_Naik, BS_Turun.
  Map<String, List<Map<String, dynamic>>> getCategorizedEntries();

  /// Running totals per category.
  Map<String, int> getSummaryTotals();

  /// Entries that couldn't be matched to nota records.
  List<Map<String, dynamic>> getUnmatchedEntries();
}
```

### 3. PaymentBottomSheet (Widget + Logic)

```dart
class PaymentBottomSheetController extends GetxController {
  var paymentMethod1 = ''.obs;
  var paymentMethod2 = ''.obs;
  var amount1 = 0.obs;
  var amount2 = 0.obs;
  var selectedBank = ''.obs;
  var buktiRef = ''.obs;
  var transactionTotal = 0.obs;

  /// Validates split payment: sum must equal total.
  bool validateSplitPayment();

  /// Returns structured payment data for order save.
  Map<String, dynamic> getPaymentData();
}
```

### 4. DiskonAkumulasiService

```dart
class DiskonAkumulasiService extends GetxService {
  var isOnCooldown = false.obs;
  var cooldownRemaining = 0.obs;
  var lastResult = Rxn<DiskonAkumulasiResult>();

  /// Calls hitDiskonAkumulasi with cooldown enforcement (5-10s).
  Future<DiskonAkumulasiResult?> fetchDiskonAkumulasi(String customerId);

  /// Applies discount to transaction total.
  int applyDiscount(int currentTotal, int nominalPakai);
}
```

### 5. Print Integration (extensions to SalesOrderEntryController)

```dart
// Methods added to SalesOrderEntryController:
Future<void> _printAfterSave(PrintDocumentType type, Map<String, dynamic> data);
Future<void> _reprintLastOrder();
bool _shouldPrint(PrintDocumentType type); // reads shared_preferences
```

### 6. Barcode Scan Deep Integration (extensions to SalesOrderEntryController)

```dart
// Methods and state added to SalesOrderEntryController:
var isFromScan = false.obs;
var isScanCust = false.obs;

Future<void> startScan({bool forCustomer = false});
Future<void> _handleScanResult(String? barcode);
Map<String, dynamic> _buildScanContext();
void _restoreFromScanContext(Map<String, dynamic> context);
```

### 7. SelisihManager

```dart
class SelisihManager extends GetxService {
  /// Calculates discrepancy: iPcsisi - iPcsturun.
  int calculateSelisih(int iPcsisi, int iPcsturun);

  /// Returns all products with non-zero discrepancy.
  Future<List<SelisihEntry>> getDiscrepancies(String tanggal, String noKendaraan);

  /// Creates a correction order linked via sNonotaSelisih.
  Future<bool> createCorrectionOrder(String originalNonota, String productId);

  /// Prevents duplicates by checking existing correction links.
  Future<bool> hasCorrectionOrder(String originalNonota, String productId);

  /// Fetches detail from API, falls back to local calc.
  Future<SelisihDetail?> fetchDetail(String productId, String noKendaraan);
}
```

### 8. Discount Status Check (embedded in SalesOrderEntryController)

```dart
// State and methods in SalesOrderEntryController:
var isDiskonAkumulasiActive = false.obs;
DateTime? _lastDiskonStatusCheck;
Map<String, dynamic>? _cachedDiskonStatus;

Future<void> _checkDiskonStatus();  // 10-minute throttle
bool _isDiskonStatusCacheValid();
```

### 9. PromoPoinService

```dart
class PromoPoinService extends GetxService {
  /// Syncs promo poin data from server to local PromoPoinTable.
  Future<void> syncFromServer();

  /// Gets poin value for a product.
  int? getPoinProduk(String productId);

  /// Validates date range for promo validity.
  bool isPoinTanggalValid(String productId, String transactionDate);

  /// Gets the applicable unit (per peti, per pcs).
  String? getPoinSatuan(String productId);

  /// Checks remaining quota.
  int getRemainingQuota(String productId);
}
```

### 10. CrashReporter Per-Item Logging (extension method)

```dart
extension CrashReporterSOLogging on CrashReporter {
  /// Logs per-item custom keys for crash context.
  void logOrderContext({
    required List<Map<String, dynamic>> cartItems,
    required int totalBarang,
    required int subTotal,
    required int total,
    required String metodeBayar,
  });
}
```

### 11. Network Offline Guards (embedded in SalesOrderEntryController)

```dart
// State and methods:
var isOfflineMode = false.obs;

void _onConnectivityChanged(ConnectivityState state);
bool _canPerformOnlineOperation();
List<String> getDisabledPaymentMethods();
```

### 12. PromoHargaSyncService

```dart
class PromoHargaSyncService extends GetxService {
  /// Gets total promo qty already claimed across all kelilingan.
  Future<int> getPromoQtyAcrossRoutes(String custId, String productId, String date);

  /// Determines remaining promo eligibility.
  int getRemainingPromoQty(int promoLimit, int totalClaimed);

  /// Recalculates after cancellation.
  Future<void> recalculateOnCancellation(String custId, String productId, String date);

  /// Checks data staleness.
  bool isDataStale(DateTime sessionStart);
}
```

## Data Models

### New Database Tables (additions to DatabaseHelper)

```sql
-- Price lock cache
CREATE TABLE IF NOT EXISTS tb_kunci_harga (
  id_cust VARCHAR NOT NULL DEFAULT '',
  idprod VARCHAR NOT NULL DEFAULT '',
  harga_kunci INT DEFAULT 0,
  last_sync VARCHAR DEFAULT '',
  PRIMARY KEY (id_cust, idprod)
);

-- Lembar Kelilingan entries
CREATE TABLE IF NOT EXISTS tb_lembar_kelilingan (
  tanggal VARCHAR NOT NULL DEFAULT '',
  nokend VARCHAR NOT NULL DEFAULT '',
  idprod VARCHAR DEFAULT '',
  id_cust VARCHAR DEFAULT '',
  kategori VARCHAR DEFAULT '',  -- 'terjual', 'bs_naik', 'bs_turun'
  qty INT DEFAULT 0,
  pcs INT DEFAULT 0,
  nonota VARCHAR DEFAULT '',
  matched INT DEFAULT 0,
  last_sync VARCHAR DEFAULT ''
);

-- Promo harga cross-route tracking
CREATE TABLE IF NOT EXISTS tb_promo_harga_track (
  tanggal VARCHAR NOT NULL DEFAULT '',
  id_cust VARCHAR NOT NULL DEFAULT '',
  idprod VARCHAR NOT NULL DEFAULT '',
  kelilingan VARCHAR NOT NULL DEFAULT '',
  promo_qty INT DEFAULT 0,
  nonota VARCHAR DEFAULT '',
  last_sync VARCHAR DEFAULT ''
);
```

### New Dart Models

```dart
class KunciHargaEntry {
  final String customerId;
  final String productId;
  final int lockedPrice;
  final String lastSync;
}

class LembarKelilinganEntry {
  final String tanggal;
  final String noKendaraan;
  final String productId;
  final String customerId;
  final String kategori; // 'terjual' | 'bs_naik' | 'bs_turun'
  final int qty;
  final int pcs;
  final String nonota;
  final bool matched;
}

class DiskonAkumulasiResult {
  final int totalPoin;
  final int nominalTransaksi;
  final int nominalDiskon;
  final int nominalPakai;
  final int sisa;
}

class SelisihEntry {
  final String productId;
  final String productName;
  final int iPcsisi;
  final int iPcsturun;
  final int iSelisih;
  final String? nonotaSelisih; // linked correction order
}

class PromoHargaTrack {
  final String tanggal;
  final String customerId;
  final String productId;
  final String kelilingan;
  final int promoQty;
  final String nonota;
}
```

### Existing Tables Usage

| Table | Used By | Purpose |
|-------|---------|---------|
| tb_order | SelisihManager, PromoHargaSyncService | Read order records for cross-route lookup |
| tb_order_detail | PromoHargaSyncService | Sum promo quantities across kelilingan |
| tb_produk | KunciHargaService, PromoPoinService | Product lookup, price validation |
| tb_customer | ScannerController integration | Customer barcode resolution |
| tb_bank_cust | PaymentBottomSheet | Bank dropdown population |
| tb_promo_poin | PromoPoinService | Promo point local cache |
| tb_selisih | SelisihManager | Discrepancy tracking |
| tb_setting | Various | Feature flags, print settings |

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Price lock enforcement is total

*For any* product-customer combination where a price lock entry exists, the resolved price SHALL always equal the locked price regardless of jenis_harga, harga_lama toggle state, or promo pricing.

**Validates: Requirements 1.2, 1.3**

### Property 2: Route sheet categorization is exhaustive and exclusive

*For any* route sheet entry received from the API, it SHALL be classified into exactly one of {Terjual, BS_Naik, BS_Turun}, and the sum of items across all three categories SHALL equal the total item count.

**Validates: Requirements 2.2, 2.7**

### Property 3: Split payment sum equals transaction total

*For any* dual-payment configuration in the PaymentBottomSheet, the sum of amount1 and amount2 SHALL equal the transaction total (totalNetto). Confirmation SHALL be blocked when the sum does not match.

**Validates: Requirements 3.3, 3.5**

### Property 4: Diskon akumulasi cooldown enforcement

*For any* sequence of calls to fetchDiskonAkumulasi, consecutive calls within the cooldown window (5–10 seconds) SHALL be rejected and the API SHALL NOT be invoked.

**Validates: Requirements 4.4, 4.5**

### Property 5: Discount application preserves invariant

*For any* transaction total T and nominalPakai N where 0 ≤ N ≤ T, applying the accumulated discount SHALL produce a result equal to T - N.

**Validates: Requirements 4.3**

### Property 6: Selisih calculation correctness

*For any* product with iPcsisi and iPcsturun values, the computed iSelisih SHALL equal iPcsisi - iPcsturun.

**Validates: Requirements 7.1**

### Property 7: Selisih correction order uniqueness

*For any* discrepancy entry, the system SHALL prevent creation of more than one correction order for the same (originalNonota, productId) pair.

**Validates: Requirements 7.6**

### Property 8: Promo poin date validity is a range check

*For any* promo poin record with start_date and end_date, and any transaction date D, isPoinTanggalValid SHALL return true if and only if start_date ≤ D ≤ end_date.

**Validates: Requirements 9.4**

### Property 9: Promo poin quota zero disables selection

*For any* promo poin record where sisapromopoin equals zero, getPoinProduk SHALL return a value indicating the promo is unavailable for that product.

**Validates: Requirements 9.6**

### Property 10: Crashlytics per-item logging truncation

*For any* cart with N items where N > 50, the CrashReporter SHALL log exactly 50 item keys plus a truncation indicator. For N ≤ 50, it SHALL log exactly N item keys.

**Validates: Requirements 10.6**

### Property 11: Crashlytics per-item key format consistency

*For any* cart item with productId, harga, qty, and poin values, the formatted key string SHALL contain all four values separated by the defined delimiter, and parsing the string back SHALL recover the original values.

**Validates: Requirements 10.5**

### Property 12: Offline guard disables network-dependent operations

*For any* disconnected network state (from NetworkMonitor or manual offline preference), all sync-dependent operations SHALL be disabled, and only Tunai payment SHALL be available.

**Validates: Requirements 11.3, 11.4, 11.7**

### Property 13: Promo harga cross-route total is additive

*For any* customer-product-date combination, the total promo quantity across all kelilingan SHALL equal the sum of individual promo quantities per kelilingan. When combined total exceeds the promo limit, excess quantity SHALL be priced at regular rate.

**Validates: Requirements 12.1, 12.3**

### Property 14: Promo quota recalculation on cancellation

*For any* cancelled order on kelilingan K for customer C and product P, the available promo quota for C-P on other kelilingan SHALL increase by the cancelled promo quantity.

**Validates: Requirements 12.5**

### Property 15: Discount status check throttle enforcement

*For any* sequence of checkDiskonStatus calls, calls within the 10-minute throttle window for the same date SHALL return the cached result without making an API call.

**Validates: Requirements 8.2, 8.4**

## Error Handling

| Component | Error Condition | Strategy |
|-----------|----------------|----------|
| KunciHargaService | API failure | Fall back to local tb_kunci_harga cache (Req 1.6) |
| KunciHargaService | Product not in local table | Skip entry, log warning via CrashReporter (Req 1.7) |
| LembarKelilinganService | API failure | Show retry option + load from tb_lembar_kelilingan cache (Req 2.6) |
| PaymentBottomSheet | User dismisses | Do not save order, return to cart (Req 3.7) |
| DiskonAkumulasiService | API failure | Show error, retain previous total (Req 4.7) |
| PrintService | Connection failure | Show error with retry/skip dialog (Req 5.7) |
| PrintService | Already printing | Queue new request (Req 5.4) |
| ScannerController | Barcode not resolved | Show "item not found", return focus to scanner (Req 6.6) |
| SelisihManager | API failure | Use local LembarKelilingan data for calculation (Req 7.7) |
| PromoPoinService | Sync failure | Use local cache, show staleness timestamp (Req 9.7) |
| CrashReporter | Logging exception | Catch silently, proceed with save (Req 10.7) |
| NetworkMonitor | Connectivity state | Disable online-only features, show offline banner (Req 11.2) |
| PromoHargaSyncService | Stale data | Display staleness warning, recommend manual sync (Req 12.7) |
| Discount Status Check | API failure + no cache | Default isDiskonAkumulasiActive to false (Req 8.7) |

## Testing Strategy

### Property-Based Testing (using `glados`)

The project uses the **glados** Dart PBT library. Each correctness property above will be implemented as a property-based test with minimum 100 iterations.

**Configuration:**
- Library: `glados` (already in dev_dependencies)
- Minimum iterations: 100 per property
- Tag format: `// Feature: native-feature-gaps, Property {N}: {title}`

**Key property tests:**
1. **Price lock enforcement** — Generate random jenis_harga values, harga_lama toggles, and promo states; verify locked price always wins.
2. **Route sheet categorization** — Generate random entry lists; verify exhaustive + exclusive classification and total count invariant.
3. **Split payment sum** — Generate random dual-amount pairs; verify validation rejects non-matching sums.
4. **Cooldown enforcement** — Generate random timestamp sequences; verify consecutive calls within window are rejected.
5. **Discount arithmetic** — Generate random (total, nominalPakai) pairs; verify T - N result.
6. **Selisih calculation** — Generate random (iPcsisi, iPcsturun) pairs; verify difference.
7. **Correction order uniqueness** — Generate random duplicate creation attempts; verify only first succeeds.
8. **Date range validation** — Generate random dates and promo periods; verify correct inclusion/exclusion.
9. **Quota zero check** — Generate promo records with zero quota; verify disabled state.
10. **Truncation logic** — Generate carts with 0..100 items; verify correct key count and truncation flag.
11. **Key format round-trip** — Generate random item data; verify format→parse round trip.
12. **Offline guard** — Generate random connectivity states; verify feature availability matches.
13. **Cross-route additive total** — Generate multi-kelilingan promo quantities; verify sum and excess pricing.
14. **Cancellation recalculation** — Generate cancel scenarios; verify quota restoration.
15. **Throttle enforcement** — Generate timestamp pairs within/outside 10-min window; verify caching behavior.

### Unit Tests (example-based)

- PaymentBottomSheet: EDC selection shows bank dropdown, Tunai selection hides bank fields.
- Feature flag `isFiturAkumulasiAktif = false` hides discount button.
- Print settings from shared_preferences correctly toggle print invocation.
- Barcode scan with `isScanCust = true` resolves to customer, not product.
- Scan context round-trip: build → navigate → restore preserves all fields.
- `sNonotaSelisih` field correctly links correction to original nota.
- Offline mode from shared_preferences treated same as NetworkMonitor disconnection.

### Integration Tests

- Full SO save flow with payment bottom sheet → print → CrashReporter logging sequence.
- LembarKelilingan API fetch → categorize → persist → display cycle.
- KunciHarga API fetch → cache → offline fallback cycle.
- Promo poin sync → local query → quota check flow.

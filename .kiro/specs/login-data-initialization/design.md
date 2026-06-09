# Design Document: Login Data Initialization

## Overview

This design completes the Flutter login data initialization flow to achieve full parity with the native Android `LoginActivity.java`. The existing `AuthController` only syncs 4 tables (daerah, diskon, produk, kelilingan). This feature extends the sync chain to include customer, bank_cust, bank_jual, kota, histori_jualprod, promo_poin, and kendaraan tables. It also adds default setting initialization (`cekSettingUtama`), a "Setting Program" UI screen with toggle switches, offline login support from the shared PenjualanDB, and per-step sync error handling with status feedback.

The design follows the existing patterns established in the codebase: GetX for state management, Dio-based `ApiProvider` for network calls, `DatabaseHelper` for SQLite access via sqflite, and model classes with `fromJson`/`toMap` serialization.

## Architecture

The feature extends the existing login architecture without introducing new layers. The sync chain is expanded within `AuthController._syncMasterData()`, and a new `SettingInitializer` utility class handles default setting creation. A new `SettingProgramController` + `SettingProgramView` provides the settings UI.

```mermaid
flowchart TD
    A[LoginView] --> B[AuthController]
    B --> C{isOffline?}
    C -->|Yes| D[Load from local PenjualanDB]
    C -->|No| E[Sync Sales Setting]
    E --> F[Sales Init / Version Check]
    F --> G[Sync Master Data Chain]
    G --> G1[daerah]
    G1 --> G2[diskon]
    G2 --> G3[produk]
    G3 --> G4[kelilingan]
    G4 --> G5[customer per daerah]
    G5 --> G6[bank_cust]
    G6 --> G7[bank_jual]
    G7 --> G8[kota]
    G8 --> G9[histori_jualprod per customer]
    G9 --> G10[promo_poin]
    G10 --> G11[kendaraan]
    G11 --> H[Setting Initialization]
    H --> I[Load users → Siap login]
    
    J[SettingProgramView] --> K[SettingProgramController]
    K --> L[DatabaseHelper.getSetting/setSetting]
```

### Design Decisions

1. **Extend existing `_syncMasterData()` rather than creating a new service** — The sync chain is tightly coupled to the login flow's state (syncStatus observable, error handling). Keeping it in `AuthController` maintains simplicity and matches the native app's structure.

2. **Continue-on-error strategy for individual sync steps** — If one table sync fails (e.g., kota), the chain continues to the next. This mirrors the native behavior where partial data is acceptable since the user can retry.

3. **Upsert pattern for customer sync** — Customers are matched by `id_cust` and updated if existing, inserted if new. Empty API responses do NOT delete existing records (preserving offline data integrity).

4. **Replace-all pattern for diskon, promo_poin** — These tables are cleared and re-inserted on each sync since the server provides the complete current dataset.

5. **Per-customer histori_jualprod sync** — Fetches rata-rata ambil for each customer in the kelilingan. This is per-customer because the API endpoint (`getRataAmbil`) takes a single `idcust`.

6. **`SettingInitializer` as a utility class** — Keeps the setting initialization logic testable in isolation without needing the full controller lifecycle.

## Components and Interfaces

### 1. AuthController (Extended)

**File:** `lib/presentation/login/auth_controller.dart`

Extended responsibilities:
- Complete sync chain (11 tables in defined order)
- Per-step error handling with continue-on-next semantics
- syncStatus updates for each step
- Offline login flow loading all session data from local DB
- "Siap login" final status after chain completion

Key method changes:
```dart
Future<void> _syncMasterData() async {
  // Existing: daerah, diskon, produk, kelilingan
  // New: customer (per daerah), bank_cust, bank_jual, kota, 
  //      histori_jualprod (per customer), promo_poin, kendaraan
  // Each step wrapped in try-catch, continues on failure
}
```

### 2. SettingInitializer

**File:** `lib/data/local/setting_initializer.dart`

A utility class responsible for ensuring all required tb_setting keys exist with defaults. Called after sync chain completes.

```dart
class SettingInitializer {
  static const Map<String, String> defaultSettings = {
    'print_so': 'Mati',
    'print_nota': 'Mati',
    // ... all 21 toggle keys with 'Mati'
    'main_server': 'main.irasa.co.id:10103',
    'tanggal_test': '',
    'no_hp': '',
  };

  Future<void> ensureDefaults(Database db) async { ... }
}
```

### 3. ApiProvider (Extended)

**File:** `lib/data/providers/api_provider.dart`

New methods needed:
- `syncKota()` → `GET salesapp/guest/sinkron/kota`
- `syncKendaraan()` → `GET salesapp/guest/sinkron/kendaraan`

Already existing (no changes needed):
- `syncCustomer(String daerah)` — already implemented
- `syncBankCust()` — already implemented
- `syncBankJual()` — already implemented
- `getRataAmbil(String idcust)` — already implemented
- `getPromoPoin()` — already implemented

### 4. SettingProgramController

**File:** `lib/presentation/setting_program/setting_program_controller.dart`

```dart
class SettingProgramController extends GetxController {
  final settings = <String, RxBool>{}.obs;
  final mainServer = ''.obs;
  final noHp = ''.obs;
  final tanggalTest = ''.obs;
  
  Future<void> loadSettings() async { ... }
  Future<void> toggleSetting(String key, bool value) async { ... }
  Future<void> saveTextField(String key, String value) async { ... }
}
```

### 5. SettingProgramView

**File:** `lib/presentation/setting_program/setting_program_view.dart`

A `GetView<SettingProgramController>` displaying:
- 21 toggle switches (one per setting key)
- 3 editable text fields (main_server, no_hp, tanggal_test)
- Matches native Android "Setting Program" layout

### 6. Models (New)

- `BankCustModel` — simple model with `nama` field
- `BankJualModel` — model with `nama`, `jenis`, `norek` fields
- `KotaModel` — model with `kdkota`, `kota` fields
- `HistoriJualprodModel` — model with `idcust`, `idprod`, `ratamaks` fields (maps to tb_histori_jualprod)

## Data Models

### BankCustModel

```dart
class BankCustModel {
  final String nama;
  
  BankCustModel({this.nama = ''});
  
  factory BankCustModel.fromJson(dynamic json) => 
    BankCustModel(nama: json?.toString().trim() ?? '');
  
  Map<String, dynamic> toMap() => {'nama': nama};
}
```

### BankJualModel

```dart
class BankJualModel {
  final String nama;
  final String jenis;
  final String norek;
  
  BankJualModel({this.nama = '', this.jenis = '', this.norek = ''});
  
  factory BankJualModel.fromJson(Map<String, dynamic> json) => BankJualModel(
    nama: json['nama']?.toString().trim() ?? '',
    jenis: json['jenis']?.toString().trim() ?? '',
    norek: json['norek']?.toString().trim() ?? '',
  );
  
  Map<String, dynamic> toMap() => {'nama': nama, 'jenis': jenis, 'norek': norek};
  
  Map<String, dynamic> toJson() => toMap();
}
```

### KotaModel

```dart
class KotaModel {
  final String kdkota;
  final String kota;
  
  KotaModel({this.kdkota = '', this.kota = ''});
  
  factory KotaModel.fromJson(Map<String, dynamic> json) => KotaModel(
    kdkota: json['kdkota']?.toString().trim() ?? '',
    kota: json['kota']?.toString().trim() ?? '',
  );
  
  Map<String, dynamic> toMap() => {'kdkota': kdkota, 'kota': kota};
  
  Map<String, dynamic> toJson() => toMap();
}
```

### HistoriJualprodModel

```dart
class HistoriJualprodModel {
  final String idcust;
  final String idprod;
  final int ratamaks;
  
  HistoriJualprodModel({this.idcust = '', this.idprod = '', this.ratamaks = 0});
  
  factory HistoriJualprodModel.fromJson(Map<String, dynamic> json) => HistoriJualprodModel(
    idcust: json['idcust']?.toString().trim() ?? '',
    idprod: json['idprod']?.toString().trim() ?? '',
    ratamaks: _parseInt(json['ratamaks']),
  );
  
  Map<String, dynamic> toMap() => {'idcust': idcust, 'idprod': idprod, 'ratamaks': ratamaks};
  
  Map<String, dynamic> toJson() => toMap();
  
  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
```

### SettingModel (for Setting Program UI)

```dart
class SettingModel {
  final String key;
  final String value;
  
  SettingModel({required this.key, this.value = ''});
  
  bool get isActive => value == 'Aktif';
  
  factory SettingModel.fromMap(Map<String, dynamic> map) => SettingModel(
    key: map['key']?.toString() ?? '',
    value: map['value']?.toString() ?? '',
  );
}
```

### tb_setting Schema (existing)

| Column | Type | Description |
|--------|------|-------------|
| key | VARCHAR NOT NULL | Setting identifier |
| value | VARCHAR | Setting value ("Aktif"/"Mati" for toggles, free text for others) |

### Default Settings Map

| Key | Default Value | Type |
|-----|---------------|------|
| print_so | Mati | Toggle |
| print_nota | Mati | Toggle |
| print_tagihan | Mati | Toggle |
| cetak_setoran | Mati | Toggle |
| cetak_nota | Mati | Toggle |
| cetak_pkb | Mati | Toggle |
| cetak_tagihan | Mati | Toggle |
| cetak_kompetitor | Mati | Toggle |
| cetak_denominasi | Mati | Toggle |
| api_dev | Mati | Toggle |
| test_barangturun | Mati | Toggle |
| histori_poin | Mati | Toggle |
| tampil_tagihan | Mati | Toggle |
| tampil_nota | Mati | Toggle |
| tampil_so | Mati | Toggle |
| tampil_minta_muat | Mati | Toggle |
| lock_barang | Mati | Toggle |
| offline_mode | Mati | Toggle |
| lokasi_listener | Mati | Toggle |
| sampel_marketing | Mati | Toggle |
| pkb_nt | Mati | Toggle |
| main_server | main.irasa.co.id:10103 | Text |
| tanggal_test | (empty) | Text |
| no_hp | (empty) | Text |


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Setting Initialization Preserves Existing and Fills Missing

*For any* subset of pre-existing setting keys with arbitrary non-empty values in tb_setting, calling `SettingInitializer.ensureDefaults()` SHALL result in all 24 required setting keys existing in tb_setting, AND all pre-existing values SHALL remain unchanged.

**Validates: Requirements 2.1, 2.6**

### Property 2: Customer Upsert Produces No Duplicates

*For any* list of customer records persisted via upsert logic, and *for any* subsequent list containing some customers with the same `id_cust` but modified fields, after the second upsert the total count of records with a given `id_cust` SHALL be exactly 1, and the field values SHALL match the most recently persisted data.

**Validates: Requirements 3.3**

### Property 3: Customer Sync Preserves Records on Empty API Response

*For any* non-empty set of customer records stored in tb_customer for a given daerah, if the syncCustomer API returns an empty list for that daerah, all previously stored customer records for that daerah SHALL remain unchanged in tb_customer.

**Validates: Requirements 3.4**

### Property 4: Promo Poin Sync Replaces All Records

*For any* set of pre-existing tb_promo_poin records and *for any* non-null API response containing new promo_poin records, after sync completes tb_promo_poin SHALL contain exactly the new records and none of the old records.

**Validates: Requirements 4.2**

### Property 5: Promo Poin Sync Preserves Data on Error

*For any* set of pre-existing tb_promo_poin records, if the getPromoPoin API returns null or throws an error, all records in tb_promo_poin SHALL remain unchanged after the sync attempt.

**Validates: Requirements 4.3**

### Property 6: Offline Password Verification Correctness

*For any* kelilingan user with stored `sandi` value, authentication SHALL succeed if and only if the provided password exactly matches the stored `sandi`.

**Validates: Requirements 6.3**

### Property 7: Setting Toggle Persistence Round-Trip

*For any* setting key from the 21 toggle settings, toggling the setting to a boolean value SHALL persist "Aktif" (for true) or "Mati" (for false) in tb_setting, and reading it back SHALL return the same value that was set.

**Validates: Requirements 7.3**

### Property 8: Sync Chain Resilience and Status Progression

*For any* combination of individual sync step failures (0 to 11 steps failing), the sync chain SHALL: (a) attempt every step in the defined order regardless of prior failures, (b) update syncStatus with the current table name before each step, and (c) set syncStatus to "Siap login" upon completion.

**Validates: Requirements 8.1, 8.3, 8.4**

### Property 9: Histori Jualprod Replace-Per-Customer

*For any* customer and *for any* API response (including empty list), after histori sync for that customer, tb_histori_jualprod SHALL contain exactly the records from the API response for that customer's `idcust`, with each record having `idcust`, `idprod`, and `ratamaks` fields matching the API data.

**Validates: Requirements 9.2, 9.3, 9.4**

## Error Handling

### Sync Chain Error Strategy

Each sync step is wrapped in a try-catch block. On failure:
1. The error is logged via `Get.log()` 
2. `syncStatus` is updated to indicate the failed table (e.g., "Gagal sync customer, lanjut...")
3. Execution continues to the next sync step
4. No exception propagates upward

```dart
Future<void> _syncStep(String tableName, Future<void> Function() action) async {
  syncStatus.value = 'Sinkronisasi $tableName...';
  try {
    await action();
  } catch (e) {
    Get.log('[SyncChain] Gagal sync $tableName: $e');
    syncStatus.value = 'Gagal sync $tableName, lanjut...';
  }
}
```

### Complete Network Failure

If all API calls fail (detected by checking if no data was synced at all), display:
- "Tidak ada koneksi. Aktifkan mode offline atau periksa jaringan Anda."

### Permission Errors (PenjualanDB)

If `MANAGE_EXTERNAL_STORAGE` permission is denied:
- Display: "Izin penyimpanan diperlukan. Buka Settings > Apps > IRASA Sales > Permissions > Storage."
- Do not proceed with login flow

### Promo Poin Error Handling

- `getPromoPoin()` returns `null` → preserve existing data, log warning
- Network error during promo sync → preserve existing data, continue chain

### Histori Jualprod Error Handling

- `getRataAmbil(idcust)` fails for one customer → log error, continue to next customer
- Individual customer failures don't block the overall histori sync

## Testing Strategy

### Property-Based Tests (Glados)

The project uses the `glados` package (already in dev_dependencies) for property-based testing. Each property test runs a minimum of 100 iterations.

**Tests to implement:**

| Property | Test File | What it Verifies |
|----------|-----------|------------------|
| Property 1 | `test/login/setting_initializer_property_test.dart` | ensureDefaults fills missing keys, preserves existing |
| Property 2 | `test/login/customer_upsert_property_test.dart` | Upsert produces no duplicates |
| Property 3 | `test/login/customer_upsert_property_test.dart` | Empty response preserves existing customers |
| Property 4 | `test/login/promo_sync_property_test.dart` | Replace-all semantics for promo_poin |
| Property 5 | `test/login/promo_sync_property_test.dart` | Error preserves existing data |
| Property 6 | `test/login/offline_auth_property_test.dart` | Password verification correctness |
| Property 7 | `test/login/setting_toggle_property_test.dart` | Toggle persistence round-trip |
| Property 8 | `test/login/sync_chain_property_test.dart` | Resilience + status progression |
| Property 9 | `test/login/histori_sync_property_test.dart` | Replace-per-customer semantics |

**Tag format:** `Feature: login-data-initialization, Property {N}: {description}`

### Unit Tests (Example-Based)

| Test Area | What it Verifies |
|-----------|------------------|
| Sync order | Sync chain executes in the defined order (1.8) |
| Default values | All 24 keys initialized with correct defaults (2.2-2.5) |
| Offline login no API calls | Zero network requests in offline mode (6.1) |
| Offline user loading | Users loaded from local db (6.2) |
| Empty kelilingan error | Error message when no local users (6.5) |
| All-fail error message | Offline mode suggestion on total failure (8.2) |
| UI toggles rendered | Widget test for 21 switches (7.1) |
| Text fields rendered | Widget test for main_server, no_hp, tanggal_test (7.4-7.6) |

### Integration Tests

| Test Area | What it Verifies |
|-----------|------------------|
| Full sync chain | End-to-end sync with mock server, all 11 tables |
| Permission flow | MANAGE_EXTERNAL_STORAGE request on Android 11+ |
| Database file path | PenjualanDB opened at correct path |

### Test Configuration

- Property-based tests: minimum 100 iterations per property (Glados default)
- Use `sqflite_common_ffi` for in-memory SQLite testing on desktop
- Mock `ApiProvider` using Mockito for unit/property tests
- Each property test tagged with design document property reference

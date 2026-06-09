# Implementation Plan: Login Data Initialization

## Overview

Complete the Flutter login data initialization flow to achieve full parity with the native Android LoginActivity.java. This extends the existing `AuthController` sync chain from 4 tables to 11 tables, adds default setting initialization (`SettingInitializer`), implements the "Setting Program" UI screen, adds offline login support, and implements per-step sync error handling with status feedback.

## Tasks

- [ ] 1. Create new data models for extended sync chain
  - [ ] 1.1 Create BankCustModel, BankJualModel, KotaModel, and HistoriJualprodModel
    - Create `lib/data/models/bank_cust_model.dart` with `fromJson` and `toMap` methods
    - Create `lib/data/models/bank_jual_model.dart` with `fromJson` and `toMap`/`toJson` methods
    - Create `lib/data/models/kota_model.dart` with `fromJson` and `toMap`/`toJson` methods
    - Create `lib/data/models/histori_jualprod_model.dart` with `fromJson`, `toMap`/`toJson`, and `_parseInt` helper
    - Export all new models from `lib/data/models/models.dart`
    - _Requirements: 1.2, 1.3, 1.4, 1.5, 9.4_

  - [ ]* 1.2 Write unit tests for new data models
    - Test `fromJson` with valid, null, and malformed fields for each model
    - Test `toMap` round-trip consistency
    - Test `_parseInt` helper in HistoriJualprodModel with int, String, and null inputs
    - _Requirements: 1.2, 1.3, 1.4, 1.5, 9.4_

- [ ] 2. Extend ApiProvider with missing sync endpoints
  - [ ] 2.1 Add syncKota and syncKendaraan methods to ApiProvider
    - Add `Future<List<KotaModel>> syncKota()` method calling `GET salesapp/guest/sinkron/kota`
    - Add `Future<List<KendaraanModel>> syncKendaraan()` method calling `GET salesapp/guest/sinkron/kendaraan`
    - Follow existing patterns from `syncDaerah()` and `syncDiskon()` methods
    - _Requirements: 1.4, 1.7_

- [ ] 3. Implement SettingInitializer utility class
  - [ ] 3.1 Create SettingInitializer with ensureDefaults method
    - Create `lib/data/local/setting_initializer.dart`
    - Define `defaultSettings` map with all 24 keys and their default values (21 toggles with "Mati", main_server, tanggal_test, no_hp)
    - Implement `ensureDefaults(Database db)` that checks for each key and only inserts if missing
    - Use batch insert for efficiency
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6_

  - [ ]* 3.2 Write property test for SettingInitializer (Property 1)
    - **Property 1: Setting Initialization Preserves Existing and Fills Missing**
    - For any subset of pre-existing settings with non-empty values, ensureDefaults fills all 24 keys while preserving existing values
    - Use `sqflite_common_ffi` for in-memory SQLite testing
    - **Validates: Requirements 2.1, 2.6**

- [ ] 4. Extend AuthController sync chain with customer sync
  - [ ] 4.1 Implement customer sync per kelilingan in _syncMasterData
    - After kelilingan sync, retrieve daerah codes from local `tb_kelilingan` for the selected kelilingan user
    - Call `syncCustomer(daerah)` API for each daerah code
    - Implement upsert logic: insert new customers, update existing matched by `id_cust`
    - Do NOT delete existing customers when API returns empty list for a daerah
    - Wrap in try-catch with continue-on-error semantics
    - _Requirements: 1.1, 3.1, 3.2, 3.3, 3.4_

  - [ ]* 4.2 Write property test for customer upsert (Property 2)
    - **Property 2: Customer Upsert Produces No Duplicates**
    - For any list of customers with subsequent upserts, count of records per id_cust is exactly 1 with latest values
    - Use `sqflite_common_ffi` for in-memory SQLite testing
    - **Validates: Requirements 3.3**

  - [ ]* 4.3 Write property test for customer sync empty response (Property 3)
    - **Property 3: Customer Sync Preserves Records on Empty API Response**
    - For any non-empty customer set, empty API response preserves all existing records
    - **Validates: Requirements 3.4**

- [ ] 5. Extend sync chain with bank, kota, histori, promo, and kendaraan
  - [ ] 5.1 Implement bank_cust, bank_jual, and kota sync steps
    - Add bank_cust sync: call `syncBankCust()`, clear and re-insert into `tb_bank_cust`
    - Add bank_jual sync: call `syncBankJual()`, clear and re-insert into `tb_bank_jual`
    - Add kota sync: call `syncKota()`, clear and re-insert into `tb_kota`
    - Each step wrapped in `_syncStep()` helper with try-catch and status update
    - _Requirements: 1.2, 1.3, 1.4, 8.1, 8.3_

  - [ ] 5.2 Implement histori_jualprod sync per customer
    - After customer sync, iterate over each customer in the kelilingan
    - Call `getRataAmbil(idcust)` for each customer
    - For each customer: delete existing `tb_histori_jualprod` records for that `idcust`, then insert new records
    - If API returns empty list for a customer, still clear existing records for that customer
    - If API call fails for one customer, log error and continue to next customer
    - _Requirements: 1.5, 9.1, 9.2, 9.3, 9.4_

  - [ ] 5.3 Implement promo_poin sync with replace-all semantics
    - Call `getPromoPoin()` API
    - On success (non-null response): clear all `tb_promo_poin` records then insert new ones
    - On null/error: preserve existing data, log warning, continue chain
    - _Requirements: 1.6, 4.1, 4.2, 4.3_

  - [ ] 5.4 Implement kendaraan sync step
    - Call `syncKendaraan()` API
    - Upsert into `tb_kendaraan` matched by `nokend`
    - _Requirements: 1.7_

  - [ ]* 5.5 Write property test for promo_poin replace-all (Property 4)
    - **Property 4: Promo Poin Sync Replaces All Records**
    - For any pre-existing records and non-null API response, tb_promo_poin contains exactly the new records
    - **Validates: Requirements 4.2**

  - [ ]* 5.6 Write property test for promo_poin error preservation (Property 5)
    - **Property 5: Promo Poin Sync Preserves Data on Error**
    - For any pre-existing records, null/error response leaves tb_promo_poin unchanged
    - **Validates: Requirements 4.3**

  - [ ]* 5.7 Write property test for histori_jualprod per-customer (Property 9)
    - **Property 9: Histori Jualprod Replace-Per-Customer**
    - For any customer and API response, after sync tb_histori_jualprod for that customer matches API data exactly
    - **Validates: Requirements 9.2, 9.3, 9.4**

- [ ] 6. Implement sync chain error handling and _syncStep helper
  - [ ] 6.1 Refactor _syncMasterData to use _syncStep wrapper and enforce execution order
    - Create `_syncStep(String tableName, Future<void> Function() action)` helper method
    - Update syncStatus before each step, log errors on failure, continue to next step
    - Ensure defined order: daerah → diskon → produk → kelilingan → customer → bank_cust → bank_jual → kota → histori_jualprod → promo_poin → kendaraan
    - Set syncStatus to "Siap login" after chain completes
    - If all steps fail, display offline mode suggestion message
    - Call `SettingInitializer.ensureDefaults(db)` after sync chain completes
    - _Requirements: 1.8, 8.1, 8.2, 8.3, 8.4, 2.1_

  - [ ]* 6.2 Write property test for sync chain resilience (Property 8)
    - **Property 8: Sync Chain Resilience and Status Progression**
    - For any combination of step failures (0..11), chain attempts every step, updates status per step, ends with "Siap login"
    - Mock ApiProvider to simulate selective failures
    - **Validates: Requirements 8.1, 8.3, 8.4**

- [ ] 7. Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 8. Implement offline login flow
  - [ ] 8.1 Implement complete offline login in AuthController
    - When `offline_mode` setting is "Aktif", skip all server API calls
    - Load kelilingan users from local `tb_kelilingan` for user selection spinner
    - Verify password against locally stored `sandi` in `tb_kelilingan`
    - Load session data (sales name, kelilingan code, cabang, initial) from local DB
    - If no kelilingan records exist locally, display message indicating online sync required first
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [ ]* 8.2 Write property test for offline password verification (Property 6)
    - **Property 6: Offline Password Verification Correctness**
    - For any kelilingan user with stored sandi, authentication succeeds iff provided password exactly matches stored sandi
    - **Validates: Requirements 6.3**

- [ ] 9. Implement Setting Program UI screen
  - [ ] 9.1 Create SettingProgramController with load, toggle, and save methods
    - Create `lib/presentation/setting_program/setting_program_controller.dart`
    - Implement `loadSettings()` reading all 24 keys from `tb_setting`
    - Implement `toggleSetting(key, value)` persisting "Aktif"/"Mati" immediately
    - Implement `saveTextField(key, value)` for main_server, no_hp, tanggal_test
    - Use `DatabaseHelper.getSetting`/`setSetting` for persistence
    - _Requirements: 7.2, 7.3, 7.4, 7.5, 7.6_

  - [ ] 9.2 Create SettingProgramView with toggle switches and text fields
    - Create `lib/presentation/setting_program/setting_program_view.dart`
    - Display 21 toggle switches, one per setting key, showing "Aktif"=on / "Mati"=off
    - Display 3 editable text fields for main_server, no_hp, tanggal_test
    - Use `GetView<SettingProgramController>` pattern matching existing views
    - Match native Android "Setting Program" layout
    - _Requirements: 7.1, 7.4, 7.5, 7.6_

  - [ ] 9.3 Create SettingProgramBinding and register route
    - Create `lib/presentation/setting_program/setting_program_binding.dart`
    - Register route in app routes file
    - _Requirements: 7.1_

  - [ ]* 9.4 Write property test for setting toggle persistence (Property 7)
    - **Property 7: Setting Toggle Persistence Round-Trip**
    - For any setting key and boolean value, toggling persists "Aktif"/"Mati" and reading back returns the same value
    - **Validates: Requirements 7.3**

- [ ] 10. Wire all components together and verify integration
  - [ ] 10.1 Integrate SettingInitializer call and complete sync chain wiring
    - Ensure `SettingInitializer.ensureDefaults()` is called after sync chain in `_loadOnline()`
    - Verify all 11 sync steps are called in defined order in `_syncMasterData()`
    - Verify the `syncStatus` observable updates correctly at each step
    - Ensure setting_program route is accessible from the dashboard/menu
    - _Requirements: 1.8, 2.1, 8.3, 8.4_

  - [ ]* 10.2 Write integration tests for full sync chain
    - Test end-to-end sync with mocked ApiProvider verifying all 11 tables synced in order
    - Test that SettingInitializer runs after sync chain
    - Test offline mode skips all API calls
    - _Requirements: 1.8, 6.1, 2.1_

- [ ] 11. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties using the `glados` package (already in dev_dependencies)
- Unit tests validate specific examples and edge cases
- Use `sqflite_common_ffi` for in-memory SQLite testing on desktop
- Mock `ApiProvider` using Mockito for unit/property tests
- The implementation language is Dart (Flutter) as specified in the design document

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1", "2.1", "3.1"] },
    { "id": 1, "tasks": ["1.2", "3.2", "4.1"] },
    { "id": 2, "tasks": ["4.2", "4.3", "5.1"] },
    { "id": 3, "tasks": ["5.2", "5.3", "5.4"] },
    { "id": 4, "tasks": ["5.5", "5.6", "5.7", "6.1"] },
    { "id": 5, "tasks": ["6.2", "8.1"] },
    { "id": 6, "tasks": ["8.2", "9.1"] },
    { "id": 7, "tasks": ["9.2", "9.3", "9.4"] },
    { "id": 8, "tasks": ["10.1"] },
    { "id": 9, "tasks": ["10.2"] }
  ]
}
```

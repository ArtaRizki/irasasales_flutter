# Requirements Document

## Introduction

This feature completes the Flutter login data initialization flow to achieve full parity with the native Android LoginActivity.java. The native app performs a comprehensive sync chain during login that downloads all master data tables, initializes default program settings (cekSettingUtama), syncs customer-specific promo data, and supports offline login from the shared PenjualanDB SQLite file. The current Flutter AuthController only syncs 4 tables (daerah, diskon, produk, kelilingan) and lacks setting initialization, customer sync, bank sync, kota sync, histori_jualprod sync, promo_poin sync, and the "Setting Program" UI screen.

## Glossary

- **AuthController**: The Flutter GetX controller responsible for managing the login flow, user selection, password verification, and master data synchronization
- **Sync_Chain**: The ordered sequence of API calls executed during online login to download all master data from the server into the local SQLite database
- **PenjualanDB**: The shared SQLite database file (no extension) stored at `/storage/emulated/0/Download/PenjualanDB`, used by both the native Android app and the Flutter app
- **Setting_Initializer**: The component responsible for creating default tb_setting rows for all toggle settings on first login (equivalent to native cekSettingUtama)
- **Setting_Program_Screen**: The Flutter UI screen displaying toggle switches for all program settings, matching the native Android "Setting Program" layout
- **Customer_Sync**: The process of downloading customer records from the server filtered by daerah/kelilingan assignment
- **Promo_Sync**: The process of downloading promo_poin records for customers in the selected kelilingan route
- **Offline_Login**: A login mode where the app authenticates and loads all data exclusively from the local PenjualanDB without making server API calls
- **tb_setting**: The SQLite table storing key-value pairs for program toggle settings

## Requirements

### Requirement 1: Complete Master Data Sync Chain

**User Story:** As a sales person, I want all master data to be downloaded during login, so that I have complete data for my route operations without needing additional network calls later.

#### Acceptance Criteria

1. WHEN online login is initiated, THE Sync_Chain SHALL download and persist customer records by calling the syncCustomer API for each daerah associated with the selected kelilingan
2. WHEN online login is initiated, THE Sync_Chain SHALL download and persist bank_cust records from the syncBankCust API into tb_bank_cust
3. WHEN online login is initiated, THE Sync_Chain SHALL download and persist bank_jual records from the syncBankJual API into tb_bank_jual
4. WHEN online login is initiated, THE Sync_Chain SHALL download and persist kota records from the server into tb_kota
5. WHEN online login is initiated, THE Sync_Chain SHALL download and persist histori_jualprod (rata-rata ambil) records for each customer in the selected kelilingan into tb_histori_jualprod
6. WHEN online login is initiated, THE Sync_Chain SHALL download and persist promo_poin records from the getPromoPoin API into tb_promo_poin
7. WHEN online login is initiated, THE Sync_Chain SHALL download and persist kendaraan records into tb_kendaraan
8. THE Sync_Chain SHALL execute all sync operations in a defined order: daerah, diskon, produk, kelilingan, customer, bank_cust, bank_jual, kota, histori_jualprod, promo_poin, kendaraan

### Requirement 2: Default Setting Initialization

**User Story:** As a sales person, I want all program settings to have default values after first login, so that the app behaves correctly without manual configuration.

#### Acceptance Criteria

1. WHEN online login completes the sync chain, THE Setting_Initializer SHALL check tb_setting for each required setting key and create a row with a default value if the key does not exist
2. THE Setting_Initializer SHALL initialize the following setting keys with default value "Mati": print_so, print_nota, print_tagihan, cetak_setoran, cetak_nota, cetak_pkb, cetak_tagihan, cetak_kompetitor, cetak_denominasi, api_dev, test_barangturun, histori_poin, tampil_tagihan, tampil_nota, tampil_so, tampil_minta_muat, lock_barang, offline_mode, lokasi_listener, sampel_marketing, pkb_nt
3. THE Setting_Initializer SHALL initialize the "main_server" setting key with default value "main.irasa.co.id:10103"
4. THE Setting_Initializer SHALL initialize the "tanggal_test" setting key with an empty string default value
5. THE Setting_Initializer SHALL initialize the "no_hp" setting key with an empty string default value
6. WHEN a setting key already exists in tb_setting, THE Setting_Initializer SHALL preserve the existing value and not overwrite the row

### Requirement 3: Customer Sync Per Kelilingan

**User Story:** As a sales person, I want my assigned customers to be available locally after login, so that I can create orders and access customer info while on my route.

#### Acceptance Criteria

1. WHEN the kelilingan sync completes, THE Customer_Sync SHALL retrieve the list of daerah codes assigned to the selected kelilingan user
2. WHEN daerah codes are available, THE Customer_Sync SHALL call the syncCustomer API for each daerah code and persist all returned customer records into tb_customer
3. WHEN persisting customer records, THE Customer_Sync SHALL use upsert logic: insert new customers and update existing customers matched by id_cust
4. WHEN the syncCustomer API returns an empty list for a daerah, THE Customer_Sync SHALL not delete existing customer records for that daerah from tb_customer

### Requirement 4: Promo Poin Sync During Login

**User Story:** As a sales person, I want promo poin data to be available locally after login, so that I can apply promotional point discounts during order entry.

#### Acceptance Criteria

1. WHEN online login is initiated, THE Promo_Sync SHALL download promo_poin records from the getPromoPoin API endpoint
2. WHEN promo_poin records are received, THE Promo_Sync SHALL clear existing tb_promo_poin data and insert all new records
3. WHEN the getPromoPoin API returns null or an error, THE Promo_Sync SHALL preserve existing tb_promo_poin data and log the error without blocking the login flow

### Requirement 5: Shared PenjualanDB File Access

**User Story:** As a sales person using both native and Flutter apps, I want both apps to read and write the same database file, so that data entered in one app is accessible in the other.

#### Acceptance Criteria

1. THE AuthController SHALL open the SQLite database file at the path `/storage/emulated/0/Download/PenjualanDB` (no file extension)
2. WHEN the `/storage/emulated/0/Download/` directory does not exist, THE AuthController SHALL create the directory before opening the database
3. THE AuthController SHALL request and verify MANAGE_EXTERNAL_STORAGE permission on Android 11+ before attempting to open PenjualanDB
4. IF the database file cannot be opened due to permission denial, THEN THE AuthController SHALL display an error message instructing the user to grant storage permission

### Requirement 6: Offline Login Data Loading

**User Story:** As a sales person in an area without internet, I want to log in and access all previously synced data, so that I can continue my route operations offline.

#### Acceptance Criteria

1. WHILE offline_mode setting is "Aktif", THE AuthController SHALL skip all server API calls during login
2. WHILE offline_mode setting is "Aktif", THE AuthController SHALL load kelilingan users from the local tb_kelilingan table for the user selection spinner
3. WHILE offline_mode setting is "Aktif", THE AuthController SHALL verify the selected user password against the locally stored sandi in tb_kelilingan
4. WHILE offline_mode setting is "Aktif", THE AuthController SHALL load all required session data (sales name, kelilingan code, cabang, initial) from local database tables
5. IF the local PenjualanDB contains no kelilingan records during offline login, THEN THE AuthController SHALL display a message indicating that an online sync is required first

### Requirement 7: Setting Program Screen

**User Story:** As a sales person, I want a settings screen with toggle switches for all program settings, so that I can configure app behavior (printing, display options, offline mode) without needing the native app.

#### Acceptance Criteria

1. THE Setting_Program_Screen SHALL display a toggle switch for each of the following settings: print_so, print_nota, print_tagihan, cetak_setoran, cetak_nota, cetak_pkb, cetak_tagihan, cetak_kompetitor, cetak_denominasi, api_dev, test_barangturun, histori_poin, tampil_tagihan, tampil_nota, tampil_so, tampil_minta_muat, lock_barang, offline_mode, lokasi_listener, sampel_marketing, pkb_nt
2. WHEN the Setting_Program_Screen is opened, THE Setting_Program_Screen SHALL read the current value of each setting from tb_setting and reflect the state on each toggle ("Aktif" = on, "Mati" = off)
3. WHEN a user toggles a setting switch, THE Setting_Program_Screen SHALL immediately persist the new value ("Aktif" or "Mati") to tb_setting for the corresponding key
4. THE Setting_Program_Screen SHALL display the main_server setting as an editable text field showing the current server address
5. THE Setting_Program_Screen SHALL display the no_hp setting as an editable text field showing the registered phone number
6. THE Setting_Program_Screen SHALL display the tanggal_test setting as an editable text field for test date override

### Requirement 8: Sync Error Handling

**User Story:** As a sales person, I want clear feedback when individual sync steps fail, so that I know which data might be incomplete and can retry if needed.

#### Acceptance Criteria

1. IF a single table sync API call fails (network error or server error), THEN THE Sync_Chain SHALL log the error, update the syncStatus message with the failed table name, and continue with the next sync step
2. IF all sync steps fail due to network unavailability, THEN THE AuthController SHALL display a message suggesting the user enable offline mode or check their connection
3. WHEN each sync step begins, THE AuthController SHALL update the syncStatus observable with the current table name being synced (e.g., "Sinkronisasi customer...")
4. WHEN the entire sync chain completes (with or without individual failures), THE AuthController SHALL set syncStatus to "Siap login" to indicate readiness

### Requirement 9: Histori Jualprod Sync

**User Story:** As a sales person, I want average purchase history (rata-rata ambil) data available locally, so that I can see each customer's typical order quantities during order entry.

#### Acceptance Criteria

1. WHEN customer sync completes, THE Sync_Chain SHALL call the getRataAmbil API for each customer in the selected kelilingan
2. WHEN rata-rata ambil data is received for a customer, THE Sync_Chain SHALL clear existing tb_histori_jualprod records for that customer and insert the new records
3. WHEN the getRataAmbil API returns an empty list for a customer, THE Sync_Chain SHALL clear existing tb_histori_jualprod records for that customer
4. THE Sync_Chain SHALL store each histori_jualprod record with idcust, idprod, and ratamaks fields in tb_histori_jualprod

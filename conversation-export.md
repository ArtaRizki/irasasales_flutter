# Conversation Export: irasasales Flutter Migration Analysis

## Konteks

Percakapan ini membahas analisis perbandingan antara aplikasi native Java (irasasales) dengan versi Flutter-nya, serta pembuatan requirements document untuk migrasi penuh.

---

## 1. Analisis Perbandingan Native Java vs Flutter

### Struktur Native Java (`irasasales/`)

**Activities (48 files):**
- AbsensiActivity, AjuanSampelMktActivity, BaseActivity, BiayaRiderActivity
- FullScreenBiayaRiderActivity, FullScreenHadiahActivity, FullScreenKompetitorActivity
- FullScreenPembayaranActivity, FullScreenPKBActivity, FullScreenSampleMktActivity
- HadiahActivity, KalkulatorActivity, KompetitorActivity, KunjunganActivity
- LaporanpoinActivity, LaporansoActivity, LoginActivity, MainActivity, MenuActivity
- MintaMuatActivity, PembayaranActivity, PKBActivity, RataAmbilActivity
- RekapAjuanSampelMktActivity, RekapHadiahActivity, RekapKompetitorActivity
- RekapNotaActivity, RekapPKBActivity, RekapSalesOrderActivity, RekapSampelActivity
- RekapSampelMktActivity, RekapTagihanActivity, SalesOrderActivity, SampelActivity
- SampelMktActivity, ScanActivity, SettingActivity, SubmenuSampelMktActivity
- SyncActivity, TagihanActivity, Target2Activity, Target2GlobalDetailActivity
- Target2PoinKategoriActivity, Target2PoinProdukActivity, Target2PoinProdukNonGlobalActivity
- TargetActivity, UpdateApkActivity, WaktuKelilingActivity

**Adapters (56 files):**
- AdapterCust, AdapterDaerah, AdapterKelilingan, AdapterKelilinganNama
- AdapterKendaraan, AdapterLaporanpoin, AdapterLaporanso, AdapterListBiayaRider
- AdapterListDenominasi, AdapterListDibeliKompetitor, AdapterListHistAjuanHadiah
- AdapterListHisthargaKompetitor, AdapterListInfoDenominasi, AdapterListMintaMuat
- AdapterListNota, AdapterListOrder, AdapterListPengajuanHadiah
- AdapterListPengajuanSampelMkt, AdapterListProdHadiah, AdapterListProdKompetitor
- AdapterListRataAmbil, AdapterListSampel, AdapterListSampelMkt, AdapterListTagihan
- AdapterListTrackAjuanHadiah, AdapterProduk, AdapterString
- AdapterTarget2Customer, AdapterTarget2Global, AdapterTarget2Poin
- AdapterTarget2PoinKategori, AdapterTarget2PoinProduk, AdapterTarget2Produk2in1
- AdapterTarget2Produk3in1, AdapterTarget2ProdukGlobal, AdapterTarget2ProdukNonGlobal
- AdapterTarget2ViewPager, AdapterViewPagerBiayaKanvas, AdapterViewPagerBiayaRider
- AdapterViewPagerFullScreenBiayaRider, AdapterViewPagerFullScreenKompetitor
- AdapterViewPagerFullScreenPembayaran, AdapterViewPagerFullScreenPkb
- AdapterViewPagerKompetitor, AdapterViewPagerPkb, CardAdapter, CustomArrayAdapter
- RekapAjuanSampelMktAdapter, RekapHadiahAdapter, RekapKompetitorAdapter
- RekapNotaAdapter, RekapPKBAdapter, RekapSalesOrderAdapter, RekapSampelAdapter
- RekapSampelMktAdapter, RekapTagihanAdapter

**Data Models (70 files):**
- DataAbsen, DataAkumulasiDiskonPoin, DataAkumulasiDiskonPoinHistori, DataBank
- DataBarang, DataBiayaRider, DataBiayaRiderRinci, DataCalc, DataCetakNota
- DataCustomer, DataDaerah, DataDenominasi, DataDetailCustomer, DataDiskon
- DataEksekusi, DataFotoBiayaKanvas, DataHadiah, DataHistJualProd, DataIsiNota
- DataKaryawan, DataKelilingan, DataKendaraan, DataKompetitor, DataKota
- DataLaporanso, DataLembarKelilingan, DataListBarangTurun, DataListKelilingan
- DataListKendaraan, DataListKota, DataListTracking, DataLogs, DataMasterSetting
- DataMintaMuat, DataNota, DataOrder, DataPkb, DataProduk, DataRataAmbil
- DataRekapSales, DataSalesInit, DataSalesSetting, DataSampel, DataSetNoHP
- DataTagihan, DataTarget2Customer, DataTarget2Global, DataTarget2Poin
- DataTarget2PoinKategori, DataTarget2PoinProduk, DataTarget2Produk
- DataTarget2Produk2in1, DataTarget2Produk3in1, DataTarget2ProdukGlobal
- DataTarget2ProdukNonGlobal, DataTracking, DataUbahkunjung, DataUbahkunjungDetail
- BaseResponse, CheckGroup, ConfirmBatchResponse, ConfirmCheckItem, ConfirmCheckParam
- ConfirmCheckResponse, DiskonStatusResponse, LongFixAdapter, ServerKunjungItem
- ServerNotaItem, ServerRinciItem, SyncQtyChangeParam

**DB Helpers (38 files):**
- BankCustTable, BankJualTable, ConfirmSampelTable, CustomerDraftTable, CustomerTable
- DaerahTable, DenominasiTable, DiskonTable, DynamicTable, HistoriJualprodTable
- IsiBiayaRiderTable, IsiCalcTable, IsiNotaTable, IsiOrderTable, IsiSampelTable
- KelilinganTable, KendaraanTable, KodeProduksiTable, KotaTable, LembarKelilinganTable
- LogsTable, PkbTable, ProdukTable, PromoPoinTable, RekapBiayaRiderTable
- RekapCalcTable, RekapNotaTable, RekapOrderTable, RekapSalesTable, RekapSampelTable
- SampelKodeProduksiTable, SelisihTable, ServerTable, SettingTable, SQLiteTable
- TagihanTable, UbahkunjungDetailTable, UbahkunjungTable

**Utils (42 files):**
- AESUtil, ApiClient, ApiInterface, AppExecutors, AppPreferences, AsyncResponse
- BacaLokasi, BarcodeGraphic, BarcodeScannerProcessor, BluetoothUtil
- CameraImageGraphic, CameraXViewModel, ClickPosition, ConnectionHelper
- ConnectivityService, Constants, CrashlyticsHelper, DatabaseContext, DialogUtils
- ExchangeScannedData, FetchAddressIntentService, FormatPrint, FrameMetadata
- GlobalVars, GraphicOverlay, Lokasi, MaskWatcher, NetworkChangeReceiver, NetworkUtil
- OnActivityTouchListener, OnItemClickListener, PermissionUtility, ProgressRequestBody
- RecyclerTouchListener, RootUtil, ScopedExecutor, ShadowTransformer
- SharedPrefManager, StringUtil, UploadCallbacks, VisionImageProcessor, VisionProcessorBase

**Fragments (4 files):**
- Target2CustomerFragment, Target2GlobalFragment, Target2PoinFragment, Target2ProdukFragment

**ViewModel (1 file):**
- LoginViewModel

---

### Struktur Flutter (`lib/`)

```
lib/
├── main.dart
├── app/
│   ├── routes.dart
│   └── theme.dart
├── data/
│   ├── local/
│   │   └── database_helper.dart
│   ├── models/
│   │   ├── models.dart
│   │   ├── customer_model.dart
│   │   ├── produk_model.dart
│   │   ├── daerah_model.dart
│   │   ├── kelilingan_model.dart
│   │   ├── kendaraan_model.dart
│   │   ├── diskon_model.dart
│   │   ├── sales_setting_model.dart
│   │   └── confirm_batch_model.dart
│   └── providers/
│       └── api_provider.dart
└── presentation/
    ├── dashboard/
    │   ├── dashboard_binding.dart
    │   ├── dashboard_controller.dart
    │   └── dashboard_view.dart
    ├── login/
    │   ├── auth_controller.dart
    │   ├── login_binding.dart
    │   └── login_view.dart
    ├── nota/
    │   ├── rekap_nota_binding.dart
    │   ├── rekap_nota_controller.dart
    │   ├── rekap_nota_view.dart
    │   ├── rinci_nota_binding.dart
    │   ├── rinci_nota_controller.dart
    │   └── rinci_nota_view.dart
    └── sales_order/
        ├── rekap_sales_order_binding.dart
        ├── rekap_sales_order_controller.dart
        ├── rekap_sales_order_view.dart
        ├── sales_order_entry_binding.dart
        ├── sales_order_entry_controller.dart
        └── sales_order_entry_view.dart
```

---

## 2. Hasil Analisis Gap

### Yang SUDAH diimplementasi di Flutter (~15-20%):

| Modul | Status | Keterangan |
|-------|--------|------------|
| Login | ✅ | LoginView, AuthController |
| Dashboard/Menu | ✅ | DashboardView (pengganti MenuActivity) |
| Sales Order (Entry) | ✅ | SalesOrderEntryView + Controller |
| Rekap Sales Order | ✅ | RekapSalesOrderView + Controller |
| Rekap Nota | ✅ | RekapNotaView + Controller |
| Rinci Nota | ✅ | RinciNotaView + Controller |
| Database (SQLite) | ✅ | DatabaseHelper — semua tabel utama |
| API Sync | ⚠️ Sebagian | Sync daerah, produk, customer, diskon, kelilingan, bank |
| Models | ⚠️ Sebagian | Customer, Produk, Daerah, Kelilingan, Kendaraan, Diskon, SalesSetting, ConfirmBatch |

### Yang BELUM diimplementasi di Flutter (~80%):

**Screens/Activities:**
1. Absensi (AbsensiActivity)
2. Sampel (SampelActivity, RekapSampelActivity)
3. Sampel Marketing (SampelMktActivity, AjuanSampelMktActivity, RekapSampelMktActivity, SubmenuSampelMktActivity)
4. Pembayaran/Tagihan (PembayaranActivity, TagihanActivity, RekapTagihanActivity)
5. PKB (PKBActivity, RekapPKBActivity, FullScreenPKBActivity)
6. Hadiah (HadiahActivity, RekapHadiahActivity, FullScreenHadiahActivity)
7. Kompetitor (KompetitorActivity, RekapKompetitorActivity, FullScreenKompetitorActivity)
8. Biaya Rider (BiayaRiderActivity, FullScreenBiayaRiderActivity)
9. Kunjungan (KunjunganActivity)
10. Target (TargetActivity, Target2Activity + sub-Activities)
11. Laporan (LaporanpoinActivity, LaporansoActivity)
12. Kalkulator (KalkulatorActivity)
13. Scan Barcode (ScanActivity)
14. Minta Muat (MintaMuatActivity)
15. Rata Ambil (RataAmbilActivity)
16. Waktu Keliling (WaktuKelilingActivity)
17. Sync (SyncActivity)
18. Setting (SettingActivity)
19. Update APK (UpdateApkActivity)

**Fitur Infrastruktur:**
- Bluetooth Printing (BluetoothUtil, FormatPrint)
- GPS/Location Tracking (BacaLokasi, Lokasi, FetchAddressIntentService)
- Barcode Scanner (CameraX + ML Kit)
- Network monitoring (ConnectivityService, NetworkChangeReceiver)
- Root detection (RootUtil)
- AES Encryption (AESUtil)
- Crashlytics integration (CrashlyticsHelper)
- Background connectivity service

---

## 3. Tech Stack Flutter

```yaml
dependencies:
  flutter: sdk
  get: ^4.6.6          # State management, routing, DI
  dio: ^5.7.0          # HTTP client
  sqflite: ^2.3.3+1    # SQLite database
  shared_preferences: ^2.3.2
  google_fonts: ^6.2.1
  path_provider: ^2.1.4
  path: ^1.9.0
  intl: ^0.19.0        # Date/number formatting
```

---

## 4. Requirements Document Created

File: `.kiro/specs/full-flutter-migration/requirements.md`

**28 Requirements** covering:

1. Attendance Tracking
2. Product Sampling
3. Marketing Sample Management
4. Payment Processing
5. Billing and Invoicing
6. Customer Registration (PKB)
7. Gift and Reward Management
8. Competitor Data Tracking
9. Rider Cost Tracking
10. Visit Scheduling and Tracking
11. Sales Target Management
12. Reporting
13. Pre-Order Calculator
14. Barcode Scanning
15. Stock Loading Request
16. Average Purchase History
17. Route Time Tracking
18. Full Data Synchronization
19. Application Settings
20. APK Update Mechanism
21. Bluetooth Thermal Printing
22. GPS and Location Tracking
23. Network Connectivity Monitoring
24. Security — Root Detection
25. Security — AES Encryption
26. Crash Reporting
27. Background Connectivity Service
28. Data Models Migration

Each requirement includes:
- User Story (format: As a [role], I want [feature], so that [benefit])
- Detailed Acceptance Criteria using EARS pattern (Event-Action-Response-State)
- Validation rules and error handling specifications
- Sync behavior and offline-first patterns

---

## 5. Database Schema (Already in Flutter)

The `DatabaseHelper` in Flutter already defines all necessary tables:

**Master Tables:** tb_produk, tb_daerah, tb_customer, tb_customer_draft, tb_kelilingan, tb_kendaraan, tb_diskon, tb_bank_cust, tb_bank_jual, tb_kota, tb_histori_jualprod, tb_promo_poin, tb_setting

**Transaction Tables:** tb_order, tb_order_detail, tb_header, tb_detail, tb_sales_rekap, tb_calc, tb_calc_detail, tb_sampel, tb_sampel_detail, tb_sampel_kdprod, tb_confirm_sampel

**Operational Tables:** tb_logs, tb_bayar_tagihan, tb_pkb, tb_denominasi, tb_biaya_rider, tb_biaya_rider_rinci, tb_kodeProduksi, tb_ubahkunjung, tb_ubahkunjung_detail, tb_selisih

---

## 6. API Endpoints Already Implemented

- `GET salesapp/guest/sinkron/salessetting`
- `POST salesapp/guest/init`
- `GET salesapp/guest/sinkron/daerah`
- `GET salesapp/guest/sinkron/diskon`
- `GET salesapp/guest/sinkron/produkspreader`
- `GET salesapp/guest/sinkron/kelilingan`
- `GET salesapp/guest/sinkron/customer`
- `GET salesapp/guest/sinkron/bankcust`
- `GET salesapp/guest/sinkron/bankjual`
- `GET salesapp/guest/customer/check-active-disk`
- `GET salesapp/guest/kendaraan`
- `GET salesapp/guest/master-setting`
- `POST salesapp/guest/set-nohp`
- `POST salesapp/guest/set-versi-apk`
- `POST driverapp/guest/order/check-confirm-batch`
- `POST salesapp/guest/salesorder/sync`

---

## 7. Next Steps

Setelah requirements document dibuat, langkah selanjutnya:
1. Generate Technical Design (design.md)
2. Generate Task List (tasks.md)
3. Execute tasks secara bertahap

Prioritas implementasi yang disarankan:
1. **Phase 1 - Infrastructure:** Data Models, Location Service, Network Monitor, Encryption, Crash Reporter
2. **Phase 2 - Core Business:** Sync Module, Payment, Billing, Sampel, PKB
3. **Phase 3 - Extended Features:** Target, Report, Calculator, Rider Cost, Gift, Kompetitor
4. **Phase 4 - Platform Features:** Bluetooth Printing, Barcode Scanner, APK Update, Root Detection

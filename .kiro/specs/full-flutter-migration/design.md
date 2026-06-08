# Design Document: Full Flutter Migration

## Overview

This design covers the migration of all remaining native Android Java modules to Flutter, completing the irasasales mobile application. The existing Flutter project already implements Login, Dashboard, Sales Order Entry, Rekap Sales Order, Rekap Nota, and Rinci Nota. This migration adds ~22 new feature modules and 6 infrastructure services, following the established GetX architecture pattern (binding + controller + view) with Dio for networking and sqflite for local storage.

### Design Goals

1. **Architectural Consistency** — All new modules follow the same patterns already established in the codebase
2. **Offline-First** — All transaction data is stored locally first, synced when connectivity is available
3. **Schema Parity** — Database tables and API endpoints mirror the existing Java app exactly
4. **Incremental Delivery** — Modules are independently implementable and testable

### Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| State Management | GetX (existing) | Already established in project, team familiarity |
| Networking | Dio (existing) | Already configured with interceptors and error handling |
| Local Storage | sqflite (existing) | Schema already defined, raw SQL for complex queries |
| Bluetooth Printing | `flutter_blue_plus` + ESC/POS | Most mature Flutter BLE library, ESC/POS is industry standard |
| Barcode Scanning | `mobile_scanner` | Google MLKit-based, supports Code128/EAN-13/QR |
| GPS Location | `geolocator` + `geocoding` | Best-maintained location plugin, platform-aware |
| Network Monitoring | `connectivity_plus` | Official Flutter Community plugin |
| Crash Reporting | `firebase_crashlytics` | Already used in Java app |
| AES Encryption | `encrypt` package | Dart-native AES-CBC with PKCS7 support |
| Root Detection | Method channel to native | Android-specific checks require native code |
| APK Updates | `dio` + `open_file` | Download with Dio, install via Android intent |

---

## Architecture

### High-Level System Architecture

```mermaid
graph TB
    subgraph Presentation["Presentation Layer"]
        direction LR
        Attendance[Attendance Module]
        Sample[Sample Module]
        MktSample[Marketing Sample Module]
        Payment[Payment Module]
        Billing[Billing Module]
        PKB[PKB Module]
        Gift[Gift Module]
        Competitor[Competitor Module]
        RiderCost[Rider Cost Module]
        Visit[Visit Module]
        Target[Target Module]
        Report[Report Module]
        Calculator[Calculator Module]
        Scanner[Scanner Module]
        StockLoad[Stock Loading Module]
        AvgPurchase[Average Purchase Module]
        RouteTime[Route Time Module]
        Sync[Sync Module]
        Settings[Settings Module]
        Update[Update Module]
    end

    subgraph Services["Infrastructure Services"]
        PrintSvc[Print Service]
        LocationSvc[Location Service]
        NetworkMon[Network Monitor]
        RootDet[Root Detector]
        EncryptSvc[Encryption Service]
        CrashRep[Crash Reporter]
    end

    subgraph Data["Data Layer"]
        ApiProv[ApiProvider - Dio]
        DBHelper[DatabaseHelper - sqflite]
        Models[Data Models]
        SharedPrefs[SharedPreferences]
    end

    subgraph External["External"]
        Server[Lumen API Server]
        Firebase[Firebase Crashlytics]
        BTPrinter[Bluetooth Printer]
        GPS[GPS Hardware]
    end

    Presentation --> Services
    Presentation --> Data
    Services --> Data
    ApiProv --> Server
    CrashRep --> Firebase
    PrintSvc --> BTPrinter
    LocationSvc --> GPS
```

### Module Organization Pattern

Each feature module follows the established pattern:

```
lib/presentation/{module_name}/
  ├── {module_name}_binding.dart    — GetX dependency injection
  ├── {module_name}_controller.dart — Business logic & state
  └── {module_name}_view.dart       — UI widgets
```

Infrastructure services are registered as singleton services:

```
lib/services/
  ├── print_service.dart
  ├── location_service.dart
  ├── network_monitor.dart
  ├── root_detector.dart
  ├── encryption_service.dart
  └── crash_reporter.dart
```

### Data Flow Architecture

```mermaid
sequenceDiagram
    participant UI as View
    participant Ctrl as Controller
    participant DB as DatabaseHelper
    participant API as ApiProvider
    participant Net as NetworkMonitor

    UI->>Ctrl: User Action (save record)
    Ctrl->>Ctrl: Validate input
    Ctrl->>DB: Store locally (statusSync='0')
    DB-->>Ctrl: Success
    Ctrl-->>UI: Update UI (show success)
    
    Net->>Ctrl: Connectivity available
    Ctrl->>DB: Query pending records (statusSync='0')
    DB-->>Ctrl: Pending records
    Ctrl->>API: Upload records
    API-->>Ctrl: Server confirmation
    Ctrl->>DB: Update statusSync='1'
```

---

## Components and Interfaces

### 1. Presentation Modules (New)

Each module implements the GetX triad. Below are the key controller interfaces:

#### AttendanceController
```dart
class AttendanceController extends GetxController {
  var currentDate = ''.obs;
  var currentTime = ''.obs;
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var isMockLocation = false.obs;
  var isLoading = false.obs;
  
  Future<void> captureLocation();
  Future<void> submitAttendance();
}
```

#### SampleController
```dart
class SampleController extends GetxController {
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();
  var sampleItems = <SampleItemModel>[].obs;
  var sampleRecap = <DataSampel>[].obs;
  
  Future<void> addSampleItem(String produkId, int dus, int pcs, String expDate, String kodeProduksi);
  Future<void> saveSample();
  Future<void> loadRecap();
  String generateSampleNota();
}
```

#### PaymentController
```dart
class PaymentController extends GetxController {
  var selectedCustomer = Rxn<CustomerModel>();
  var paymentAmount = 0.obs;
  var paymentMethod = ''.obs; // Tunai, EDC, Transfer, QRIS
  var bankAccount = ''.obs;
  var proofReference = ''.obs;
  var outstandingBalance = 0.obs;
  
  Future<void> savePayment();
  bool validatePayment();
}
```

#### BillingController
```dart
class BillingController extends GetxController {
  var invoiceList = <DataTagihan>[].obs;
  var selectedInvoice = Rxn<DataTagihan>();
  
  Future<void> loadOutstandingInvoices();
  Future<void> navigateToPayment(DataTagihan invoice);
}
```

#### PkbController
```dart
class PkbController extends GetxController {
  var namaCustomer = ''.obs;
  var namaToko = ''.obs;
  var ktpNik = ''.obs;
  var npwp = ''.obs;
  var alamatUsaha = ''.obs;
  var alamatRumah = ''.obs;
  var rt = ''.obs;
  var rw = ''.obs;
  var kelurahan = ''.obs;
  var kecamatan = ''.obs;
  var kabKota = ''.obs;
  var telp1 = ''.obs;
  var telp2 = ''.obs;
  var caraBayar = ''.obs;
  var koordinat = ''.obs;
  var daerahList = <DaerahModel>[].obs;
  var selectedDaerah = ''.obs;
  
  Future<void> savePkb();
  bool validatePkb();
  String generatePkbNumber();
  String generateCustomerId();
}
```

#### GiftController
```dart
class GiftController extends GetxController {
  var selectedCustomer = Rxn<CustomerModel>();
  var giftItems = <Map<String, dynamic>>[].obs;
  var giftRecap = <Map<String, dynamic>>[].obs;
  
  Future<void> addGiftItem(String itemName, int quantity);
  Future<void> saveGift();
  Future<void> loadRecap();
}
```

#### CompetitorController
```dart
class CompetitorController extends GetxController {
  var selectedCustomer = Rxn<CustomerModel>();
  var productName = ''.obs;
  var price = 0.obs;
  var quantity = 0.obs;
  var competitorRecap = <DataKompetitor>[].obs;
  
  Future<void> saveCompetitor();
  Future<void> loadRecap();
  bool validateInput();
}
```

#### RiderCostController
```dart
class RiderCostController extends GetxController {
  var costItems = <DataBiayaRiderRinci>[].obs;
  var totalCost = 0.obs;
  var isLocked = false.obs;
  var lockTimestamp = ''.obs;
  
  Future<void> addCostItem(String jenis, int nominal, String cBayar, String catatan);
  Future<void> saveCostEntry();
  Future<void> lockEntry();
  void calculateTotal();
}
```

#### VisitController
```dart
class VisitController extends GetxController {
  var visitList = <Map<String, dynamic>>[].obs;
  var currentKelilingan = ''.obs;
  var currentNokend = ''.obs;
  
  Future<void> loadVisitSchedule();
  Future<void> saveVisitChange(String nopkh, String keterangan);
  Future<void> saveVisitDetail(Map<String, dynamic> detail);
}
```

#### TargetController
```dart
class TargetController extends GetxController {
  var globalTargets = <DataTarget2Global>[].obs;
  var poinTargets = <DataTarget2Poin>[].obs;
  var poinKategoriTargets = <DataTarget2PoinKategori>[].obs;
  var poinProdukTargets = <DataTarget2PoinProduk>[].obs;
  var selectedMonth = 0.obs;
  var selectedYear = 0.obs;
  var selectedTab = 0.obs;
  
  Future<void> loadTargets();
  Future<void> filterByPeriod(int month, int year);
}
```

#### ReportController
```dart
class ReportController extends GetxController {
  var pointEntries = <Map<String, dynamic>>[].obs;
  var orderEntries = <DataLaporanso>[].obs;
  var startDate = ''.obs;
  var endDate = ''.obs;
  var selectedDaerah = ''.obs;
  var selectedCustomer = ''.obs;
  var isLoading = false.obs;
  
  Future<void> loadPointsReport();
  Future<void> loadOrderReport();
  bool validateDateRange();
}
```

#### CalculatorController
```dart
class CalculatorController extends GetxController {
  var selectedCustomer = Rxn<CustomerModel>();
  var calcItems = <Map<String, dynamic>>[].obs;
  var totalBruto = 0.obs;
  var totalNetto = 0.obs;
  var totalPoin = 0.obs;
  var discountAmount = 0.obs;
  var nonota = ''.obs;
  
  Future<void> addProduct(String produkId, int qty, int pcs);
  Future<void> saveEstimate();
  Future<void> convertToSalesOrder();
  void recalculateTotals();
}
```

#### ScannerController
```dart
class ScannerController extends GetxController {
  var scannedValue = ''.obs;
  var isScanning = false.obs;
  var errorMessage = ''.obs;
  
  void onBarcodeDetected(String value);
  Future<ProdukModel?> lookupProduct(String barcode);
  void dismiss();
}
```

#### StockLoadingController
```dart
class StockLoadingController extends GetxController {
  var selectedDate = ''.obs;
  var areaName = ''.obs;
  var productLines = <Map<String, dynamic>>[].obs;
  var notaNumber = ''.obs;
  
  Future<void> addProductLine(String produkId, int dus, int pcs);
  Future<void> saveRequest();
  String generateNotaNumber();
  double calculateTonage(String produkId, int dus, int pcs);
}
```

#### AveragePurchaseController
```dart
class AveragePurchaseController extends GetxController {
  var daerahList = <DaerahModel>[].obs;
  var customerList = <CustomerModel>[].obs;
  var selectedDaerah = ''.obs;
  var selectedCustomer = Rxn<CustomerModel>();
  var purchaseHistory = <DataRataAmbil>[].obs;
  var isLoading = false.obs;
  var sortField = ''.obs;
  var sortAscending = true.obs;
  
  Future<void> fetchHistory();
  void sortBy(String field, bool ascending);
}
```

#### RouteTimeController
```dart
class RouteTimeController extends GetxController {
  var startTime = ''.obs;
  var endTime = ''.obs;
  var selectedVehicle = ''.obs;
  var vehicleList = <KendaraanInitModel>[].obs;
  var fuelType = ''.obs;
  var fuelCost = 0.obs;
  var fuelPaymentMethod = ''.obs;
  
  Future<void> startRoute();
  Future<void> endRoute();
  Future<void> saveRouteTime();
  bool hasActiveRoute();
}
```

#### SyncController
```dart
class SyncController extends GetxController {
  var currentStep = ''.obs;
  var completedSteps = 0.obs;
  var totalSteps = 0.obs;
  var isSyncing = false.obs;
  var syncResults = <Map<String, dynamic>>[].obs;
  
  Future<void> startFullSync();
  Future<void> _downloadMasterData();
  Future<void> _uploadTransactions();
  void _reportStepResult(String stepName, bool success, int count);
}
```

#### SettingsController
```dart
class SettingsController extends GetxController {
  var serverAddress = ''.obs;
  var serverPort = ''.obs;
  var deviceId = ''.obs;
  
  Future<void> loadSettings();
  Future<void> saveSettings();
  bool validateAddress(String address);
  bool validatePort(String port);
}
```

#### UpdateController
```dart
class UpdateController extends GetxController {
  var currentVersion = ''.obs;
  var newVersion = ''.obs;
  var isUpdateAvailable = false.obs;
  var downloadProgress = 0.0.obs;
  var retryCount = 0.obs;
  
  Future<void> checkForUpdate();
  Future<void> downloadAndInstall();
}
```

### 2. Infrastructure Services

#### LocationService (Singleton via GetX)
```dart
class LocationService extends GetxService {
  var lastLatitude = 0.0.obs;
  var lastLongitude = 0.0.obs;
  var lastAltitude = 0.0.obs;
  var lastSpeed = 0.0.obs;
  var lastAccuracy = 0.0.obs;
  var lastRotation = 0.0.obs;
  var isMockLocation = false.obs;
  
  Timer? _periodicTimer;
  
  Future<LocationService> init();
  Future<void> capturePosition();
  Future<Map<String, dynamic>> getCurrentLocation({int timeoutSeconds = 30});
  void startPeriodicCapture({int intervalSeconds = 60});
  void stopPeriodicCapture();
  Future<void> _logPosition(String idCust);
}
```

#### NetworkMonitor (Singleton via GetX)
```dart
class NetworkMonitor extends GetxService {
  var connectivityState = ConnectivityState.disconnected.obs;
  var connectivityType = ''.obs;
  var _pendingRestoredEvent = false;
  
  final _debounceTimer = Rxn<Timer>();
  final List<Function(ConnectivityState)> _listeners = [];
  
  Future<NetworkMonitor> init();
  void registerListener(Function(ConnectivityState) listener);
  void unregisterListener(Function(ConnectivityState) listener);
  bool get isConnected;
  void _onConnectivityChanged(ConnectivityResult result);
}

enum ConnectivityState { connectedWifi, connectedMobile, disconnected }
```

#### PrintService (Singleton via GetX)
```dart
class PrintService extends GetxService {
  var discoveredPrinters = <BluetoothDevice>[].obs;
  var connectedPrinter = Rxn<BluetoothDevice>();
  var isPrinting = false.obs;
  
  Future<void> scanPrinters({int timeoutSeconds = 10});
  Future<void> connectToPrinter(BluetoothDevice device);
  Future<bool> printDocument(PrintDocumentType type, Map<String, dynamic> data);
  List<int> _formatEscPos(PrintDocumentType type, Map<String, dynamic> data);
  Future<void> _incrementPrintCount(String tableName, String nonota);
}

enum PrintDocumentType { salesOrder, nota, paymentReceipt, sample, pkh, denomination }
```

#### RootDetector (Singleton via GetX)
```dart
class RootDetector extends GetxService {
  var isRooted = false.obs;
  
  Future<RootDetector> init();
  Future<bool> _checkRootIndicators();
  String get statusString => isRooted.value ? '1' : '0';
}
```

#### EncryptionService
```dart
class EncryptionService {
  static const int _keySize = 16; // AES-128
  
  static String? encrypt(String plaintext, String key);
  static String? decrypt(String ciphertext, String key);
  static List<int> _deriveKey(String key);
  static List<int> _generateIV();
}
```

#### CrashReporter (Singleton via GetX)
```dart
class CrashReporter extends GetxService {
  Future<CrashReporter> init();
  void setUserIdentifier(String salesName, String deviceId, String route);
  void recordError(dynamic exception, StackTrace? stackTrace);
}
```

### 3. ApiProvider Extensions

New endpoints to add to the existing `ApiProvider`:

```dart
// ── Attendance ──
Future<Map<String, dynamic>?> syncAbsen(Map<String, dynamic> payload);

// ── Sample ──
Future<Map<String, dynamic>?> syncSampel(Map<String, dynamic> payload);
Future<List<Map<String, dynamic>>> getConfirmSampel(String tanggal, String sales);

// ── Marketing Sample ──
Future<Map<String, dynamic>?> syncSampelMarketing(Map<String, dynamic> payload);
Future<List<Map<String, dynamic>>> getSampelMarketingStatus(String tanggal, String sales);

// ── Payment ──
Future<Map<String, dynamic>?> syncBayarTagihan(Map<String, dynamic> payload);

// ── PKB ──
Future<Map<String, dynamic>?> syncPkb(Map<String, dynamic> payload);

// ── Gift ──
Future<Map<String, dynamic>?> syncHadiah(Map<String, dynamic> payload);

// ── Competitor ──
Future<Map<String, dynamic>?> syncKompetitor(Map<String, dynamic> payload);

// ── Rider Cost ──
Future<Map<String, dynamic>?> syncBiayaRider(Map<String, dynamic> payload);

// ── Visit Changes ──
Future<Map<String, dynamic>?> syncUbahKunjung(Map<String, dynamic> payload);

// ── Stock Loading ──
Future<Map<String, dynamic>?> syncMintaMuat(Map<String, dynamic> payload);

// ── Route Time ──
Future<Map<String, dynamic>?> syncSalesRekap(Map<String, dynamic> payload);

// ── Targets ──
Future<List<DataTarget2Global>> getTargetGlobal(String bulan, String tahun, String sales);
Future<List<DataTarget2Poin>> getTargetPoin(String bulan, String tahun, String sales);
Future<List<DataTarget2PoinKategori>> getTargetPoinKategori(String bulan, String tahun, String sales);
Future<List<DataTarget2PoinProduk>> getTargetPoinProduk(String bulan, String tahun, String sales, String sub);

// ── Reports ──
Future<List<Map<String, dynamic>>> getLaporanPoin(String dari, String sampai, String daerah, String idcust);
Future<List<DataLaporanso>> getLaporanSO(String dari, String sampai, String daerah, String idcust);

// ── Average Purchase ──
Future<List<DataRataAmbil>> getRataAmbil(String idcust);

// ── GPS Logs ──
Future<Map<String, dynamic>?> syncLogs(List<Map<String, dynamic>> logs);

// ── APK Update ──
Future<Map<String, dynamic>?> checkApkVersion();
Future<String?> getApkDownloadUrl(String version);
```

---

## Data Models

### New Model Classes

All models follow the established pattern: `fromJson`, `toJson`, `fromMap`, `toMap` with null-safe defaults.

```dart
/// Attendance record
class DataAbsen {
  final String tanggal;
  final String waktu;
  final String nokend;
  final String sales;
  final String lokasi;    // "lat,lng"
  final String altitude;
  final String kecepatan;
  final String akurasi;
  final String statMock;
  final String statRoot;
  final String statusSync;

  // fromJson, toJson, fromMap, toMap
}

/// Rider cost header
class DataBiayaRider {
  final String tanggal;
  final String nokend;
  final String sales;
  final String idbiaya;
  final String createdAt;
  final int total;
  final String kunciAt;

  // fromJson, toJson, fromMap, toMap
}

/// Rider cost detail line
class DataBiayaRiderRinci {
  final String tanggal;
  final String nokend;
  final String sales;
  final String idbiaya;
  final String createdAt;
  final String jenis;
  final String catatan;
  final String cBayar;
  final int nominal;

  // fromJson, toJson, fromMap, toMap
}

/// Gift distribution record
class DataHadiah {
  final String tanggal;
  final String idcust;
  final String customer;
  final String sales;
  final String item;
  final int qty;
  final String statusSync;

  // fromJson, toJson, fromMap, toMap
}

/// Competitor observation
class DataKompetitor {
  final String tanggal;
  final String idcust;
  final String customer;
  final String produk;
  final int harga;
  final int qty;
  final String sales;
  final String statusSync;

  // fromJson, toJson, fromMap, toMap
}

/// PKB customer registration
class DataPkb {
  final String nopkb;
  final String tanggal;
  final String idcust;
  final String nama;
  final String ktp;
  final String npwp;
  final String alamatusaha;
  final String alamatrumah;
  final String rtrumah;
  final String rwrumah;
  final String desarumah;
  final String camatrumah;
  final String kabkodyarumah;
  final String daerah;
  final String telp1;
  final String telp2;
  final String carabayar;
  final String statcust;
  final String salespkb;
  final String statsync;
  final String namatoko;
  final String koordinat;

  // fromJson, toJson, fromMap, toMap
}

/// Sample header (reuses tb_sampel structure)
class DataSampel {
  final String tgl;
  final String nonota;
  final String kelilingan;
  final String idCust;
  final String daerah;
  final String customer;
  final int totalTransaksi;
  final String statusSync;
  final String sales;
  final String cabang;

  // fromJson, toJson, fromMap, toMap
}

/// Billing/Invoice record
class DataTagihan {
  final String tglnota;
  final String nonota;
  final String idcust;
  final String customer;
  final int jmlTagihan;
  final int jmlBayar;
  final int sisa;
  final String cabang;

  // fromJson, toJson, fromMap, toMap
}

/// Target models
class DataTarget2Global {
  final String bulan;
  final String tahun;
  final String sales;
  final String metrik;  // poin, 2in1, 3in1, OA, EC, NOO
  final int target;
  final int actual;
  final double percentage;

  // fromJson, toJson, fromMap, toMap
}

class DataTarget2Poin {
  final String bulan;
  final String tahun;
  final String sales;
  final int targetPoin;
  final int actualPoin;
  final double percentage;

  // fromJson, toJson, fromMap, toMap
}

class DataTarget2PoinKategori {
  final String kategori;
  final int targetPoin;
  final int actualPoin;
  final double percentage;
  final int insentif;

  // fromJson, toJson, fromMap, toMap
}

class DataTarget2PoinProduk {
  final String idprod;
  final String nama;
  final String sub;     // Global, 2in1, 3in1
  final int targetPoin;
  final int actualPoin;

  // fromJson, toJson, fromMap, toMap
}

class DataTarget2Customer {
  final String idcust;
  final String nama;
  final int target;
  final int actual;

  // fromJson, toJson, fromMap, toMap
}

class DataTarget2Produk {
  final String idprod;
  final String nama;
  final int capaian;

  // fromJson, toJson, fromMap, toMap
}

/// GPS tracking log
class DataTracking {
  final String tanggal;
  final String nokend;
  final String sales;
  final String lokasi;
  final String altitude;
  final String kecepatan;
  final String akurasi;
  final String rotasi;
  final String statMock;
  final String statRoot;
  final String idCust;

  // fromJson, toJson, fromMap, toMap
}

/// Stock loading request
class DataMintaMuat {
  final String tanggal;
  final String nonota;
  final String kelilingan;
  final String daerah;
  final String sales;
  final String cabang;
  final String statusSync;
  final List<DataMintaMuatDetail> details;

  // fromJson, toJson, fromMap, toMap
}

class DataMintaMuatDetail {
  final String nonota;
  final String idprod;
  final int dus;
  final int pcs;
  final double tonage;

  // fromJson, toJson, fromMap, toMap
}

/// Average purchase history
class DataRataAmbil {
  final String idprod;
  final String lastDate;
  final int totalQty;
  final double avgQty;

  // fromJson, toJson, fromMap, toMap
}

/// Sales order report
class DataLaporanso {
  final String tanggal;
  final String nonota;
  final String daerah;
  final String customer;
  final String produk;
  final int qty;
  final int harga;
  final int poin;
  final String tglKirim;
  final String nokend;
  final String statusKirim;
  final String delnote;

  // fromJson, toJson, fromMap, toMap
}

/// Receipt printing data
class DataCetakNota {
  final String nonota;
  final String tanggal;
  final String customer;
  final String sales;
  final List<Map<String, dynamic>> items;
  final int bruto;
  final int diskon;
  final int netto;
  final int totalPoin;

  // fromJson, toJson, fromMap, toMap
}

/// Denomination summary
class DataDenominasi {
  final String tanggal;
  final String nokend;
  final String sales;
  final int nota;
  final String createdAt;
  final String printedAt;
  final String jenis;
  final int nominal;
  final int jumlah;
  final int total;

  // fromJson, toJson, fromMap, toMap
}

/// Visit change header
class DataUbahkunjung {
  final String tanggal;
  final String nokend;
  final String nopkh;
  final String keterangan;
  final String sales;
  final String cetakjam;
  final String statsync;

  // fromJson, toJson, fromMap, toMap
}

/// Visit change detail
class DataUbahkunjungDetail {
  final String tanggal;
  final String nopkh;
  final String idcust;
  final String nonota;
  final String idprod;
  final int isipeti;
  final int isisatu;
  final int turunpeti;
  final int turunsatu;
  final int bayarpeti;
  final int bayarsatu;
  final int nominal;
  final int bayarnominal;
  final String jenis;
  final int isjadwal;
  final String statsync;
  final String sales;

  // fromJson, toJson, fromMap, toMap
}
```

### Model File Organization

```
lib/data/models/
  ├── models.dart              — barrel export (existing, extend)
  ├── customer_model.dart      — (existing)
  ├── produk_model.dart        — (existing)
  ├── daerah_model.dart        — (existing)
  ├── ...                      — (existing models)
  ├── data_absen.dart          — NEW
  ├── data_biaya_rider.dart    — NEW
  ├── data_biaya_rider_rinci.dart — NEW
  ├── data_hadiah.dart         — NEW
  ├── data_kompetitor.dart     — NEW
  ├── data_pkb.dart            — NEW
  ├── data_sampel.dart         — NEW
  ├── data_tagihan.dart        — NEW
  ├── data_target_models.dart  — NEW (all target sub-models)
  ├── data_tracking.dart       — NEW
  ├── data_minta_muat.dart     — NEW
  ├── data_rata_ambil.dart     — NEW
  ├── data_laporanso.dart      — NEW
  ├── data_cetak_nota.dart     — NEW
  ├── data_denominasi.dart     — NEW
  ├── data_ubahkunjung.dart    — NEW
  └── data_ubahkunjung_detail.dart — NEW
```

---


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Model JSON serialization round-trip

*For any* valid data model instance (DataAbsen, DataBiayaRider, DataBiayaRiderRinci, DataHadiah, DataKompetitor, DataPkb, DataSampel, DataTagihan, DataTarget2Global, DataTarget2Poin, DataTarget2PoinKategori, DataTarget2PoinProduk, DataTarget2Produk, DataTracking, DataMintaMuat, DataRataAmbil, DataLaporanso, DataCetakNota, DataDenominasi, DataUbahkunjung, DataUbahkunjungDetail), calling `fromJson(instance.toJson())` SHALL produce an object whose fields are all equal to the original instance.

**Validates: Requirements 28.2, 28.5**

### Property 2: Model Map serialization round-trip

*For any* valid data model instance of any transaction type, calling `fromMap(instance.toMap())` SHALL produce an object whose fields are all equal to the original instance.

**Validates: Requirements 28.3, 28.5**

### Property 3: Model deserialization null safety

*For any* Map<String, dynamic> with arbitrarily null or missing fields, calling `fromJson` or `fromMap` on any model class SHALL NOT throw an exception, and SHALL assign type-appropriate defaults (empty string for String, 0 for int, 0.0 for double).

**Validates: Requirements 28.4**

### Property 4: AES encryption round-trip

*For any* non-empty plaintext string and valid 16-byte key, encrypting with `EncryptionService.encrypt` then decrypting with `EncryptionService.decrypt` SHALL produce the original plaintext string.

**Validates: Requirements 25.1, 25.2**

### Property 5: Calculator line-item total formula

*For any* product with a known unit price and isipeti (pieces-per-carton), and any non-negative qty (dus) and pcs values where pcs < isipeti, the computed line-item total SHALL equal `(qty * isipeti + pcs) * unitPrice`.

**Validates: Requirements 13.2**

### Property 6: Rider cost running total invariant

*For any* list of rider cost detail items with positive nominal values, the running total displayed SHALL equal the arithmetic sum of all item nominal values.

**Validates: Requirements 9.3**

### Property 7: Required field validation rejects incomplete records

*For any* transaction record (sample, marketing sample, gift, competitor, rider cost, visit change) where one or more mandatory fields are empty or zero, the corresponding module's validate function SHALL return false and identify the missing fields.

**Validates: Requirements 2.3, 3.6, 7.3, 8.6, 9.2, 10.3**

### Property 8: Generated identifier format compliance

*For any* valid date, sequence number, kelilingan code, and branch code, the generated identifiers (sample nota, PKB number, stock loading nota) SHALL match their defined format patterns: sample nota = date-prefix + 2-digit suffix; PKB = "PKB" + YY + MM + 4-digit-seq + kelilingan + kota; stock loading = "LPMB/{branch}/{date}{kelilingan}".

**Validates: Requirements 2.4, 6.4, 15.3**

### Property 9: Payment amount validation

*For any* payment record where the entered payment amount does not equal the outstanding invoice balance, the Payment_Module validation SHALL reject the payment. Conversely, for any payment where amount equals outstanding balance, validation SHALL pass (assuming all other fields are valid).

**Validates: Requirements 4.5**

### Property 10: Settings input validation

*For any* string input, the Settings_Module SHALL accept it as a server address if and only if it is a valid IPv4 address (four dot-separated octets each 0–255) or a valid hostname (alphanumeric segments separated by dots, each segment 1–63 characters, total ≤ 253). The Settings_Module SHALL accept a port value if and only if it is a numeric integer in the range 1–65535.

**Validates: Requirements 19.3, 19.4**

### Property 11: Date range constraint for reports

*For any* start date and end date pair, the Report_Module validation SHALL accept the range if and only if start date ≤ end date AND the difference between start and end is at most 2 months.

**Validates: Requirements 12.3**

### Property 12: Stock loading tonage calculation

*For any* product with a known tonage-per-dus value and pcs-to-dus conversion ratio, and any non-negative dus and pcs quantities, the computed tonage SHALL equal `(dus + pcs / isipeti) * tonagePerDus`.

**Validates: Requirements 15.2**

---

## Error Handling

### Error Handling Strategy

| Layer | Strategy | Implementation |
|-------|----------|----------------|
| Network (Dio) | Catch `DioException`, log via `Get.log`, return null/empty | Existing `_handleError` pattern in ApiProvider |
| Database (sqflite) | Catch `DatabaseException`, display user message, log | Try-catch in controller methods |
| Location (GPS) | Timeout after 30s, return error state | `Future.timeout` with fallback |
| Bluetooth (Print) | Connection timeout 5-10s, display printer-specific error | BLE state machine with timeout |
| Sync Operations | Per-step try-catch, skip failed step, continue | SyncController orchestration |
| Validation | Return validation result with field-specific messages | Controller `validate*()` methods |
| Encryption | Return null on failure, log error | Static method with try-catch |

### Error Recovery Patterns

1. **Offline-First Recovery**: All transaction records are stored locally first. Network failures never lose data. Sync retries on next connectivity event.

2. **Graceful Degradation**: If GPS fails, allow form save with empty coordinates (PKB). If printer fails, retain document ready-to-print.

3. **Fail-Safe Defaults**: Root detection defaults to "rooted" on error. Encryption returns null on decryption failure (caller handles).

4. **User Communication**: All error states display Indonesian-language messages via `Get.snackbar` or inline form errors. Loading states use `isLoading.obs` pattern.

### Sync Error Handling Flow

```mermaid
flowchart TD
    A[Start Sync Step] --> B{Network Available?}
    B -->|No| C[Log Error, Skip Step]
    B -->|Yes| D[Execute API Call]
    D --> E{Response OK?}
    E -->|Yes| F[Update statusSync='1']
    E -->|No| G{Timeout?}
    G -->|Yes| H[Log Timeout, Skip Step]
    G -->|No| I[Log Server Error, Skip Step]
    C --> J[Continue Next Step]
    H --> J
    I --> J
    F --> J
```

---

## Testing Strategy

### Testing Approach

This migration uses a dual testing strategy:

1. **Property-Based Tests** — For data model serialization, pure business logic (calculations, validations, format generation), and encryption round-trips
2. **Unit Tests (Example-Based)** — For controller behavior, specific UI states, edge cases
3. **Integration Tests** — For database operations, API sync flows, hardware service interactions

### Property-Based Testing Configuration

- **Library**: `dart_check` (Dart property-based testing library) or `glados` for Dart
- **Minimum iterations**: 100 per property
- **Tag format**: `// Feature: full-flutter-migration, Property {N}: {description}`

### Test Organization

```
test/
  ├── models/
  │   ├── data_absen_test.dart
  │   ├── data_biaya_rider_test.dart
  │   ├── ... (one per model)
  │   └── model_roundtrip_property_test.dart  ← PBT: Properties 1, 2, 3
  ├── services/
  │   ├── encryption_service_test.dart        ← PBT: Property 4
  │   ├── location_service_test.dart
  │   ├── network_monitor_test.dart
  │   └── root_detector_test.dart
  ├── presentation/
  │   ├── calculator/
  │   │   └── calculator_controller_test.dart ← PBT: Property 5
  │   ├── rider_cost/
  │   │   └── rider_cost_controller_test.dart ← PBT: Property 6
  │   ├── payment/
  │   │   └── payment_controller_test.dart    ← PBT: Property 9
  │   ├── settings/
  │   │   └── settings_controller_test.dart   ← PBT: Property 10
  │   ├── report/
  │   │   └── report_controller_test.dart     ← PBT: Property 11
  │   └── stock_loading/
  │       └── stock_loading_controller_test.dart ← PBT: Property 12
  ├── validation/
  │   ├── required_fields_property_test.dart  ← PBT: Property 7
  │   └── id_generation_property_test.dart    ← PBT: Property 8
  └── integration/
      ├── sync_module_test.dart
      ├── database_helper_test.dart
      └── api_provider_test.dart
```

### Property Test Implementation Notes

Each property test must:
- Run minimum 100 iterations with randomized inputs
- Reference its design property in a comment tag
- Use generators appropriate to the domain (e.g., valid date strings, positive integers, Unicode strings for names)
- Assert the property universally without exception

### Unit Test Coverage Priorities

| Priority | Area | Rationale |
|----------|------|-----------|
| High | Validation logic (all modules) | Prevents invalid data entering database |
| High | Pricing/discount calculations | Financial accuracy is critical |
| High | Nota/ID generation | Must be unique and format-compliant |
| Medium | Sync orchestration | Complex multi-step flow |
| Medium | State transitions (lock, start/end route) | Prevents illegal state |
| Low | UI rendering | Covered by widget tests if needed |

### Dependencies to Add for Testing

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  glados: ^1.1.1          # Property-based testing
  mockito: ^5.4.4         # Mocking
  build_runner: ^2.4.8    # Code generation for mocks
```

---

## Routes Extension

New routes to register in `AppRoutes` and `AppPages`:

```dart
// New route constants
static const String attendance = '/attendance';
static const String sample = '/sample';
static const String sampleEntry = '/sample-entry';
static const String sampleRecap = '/sample-recap';
static const String marketingSample = '/marketing-sample';
static const String payment = '/payment';
static const String billing = '/billing';
static const String pkb = '/pkb';
static const String pkbEntry = '/pkb-entry';
static const String pkbRecap = '/pkb-recap';
static const String gift = '/gift';
static const String giftEntry = '/gift-entry';
static const String competitor = '/competitor';
static const String competitorEntry = '/competitor-entry';
static const String riderCost = '/rider-cost';
static const String visit = '/visit';
static const String target = '/target';
static const String report = '/report';
static const String calculator = '/calculator';
static const String calculatorEntry = '/calculator-entry';
static const String scanner = '/scanner';
static const String stockLoading = '/stock-loading';
static const String averagePurchase = '/average-purchase';
static const String routeTime = '/route-time';
static const String sync = '/sync';
static const String settings = '/settings';
static const String update = '/update';
```

---

## Service Initialization

Services are initialized at app startup using GetX service pattern:

```dart
// In main.dart or initial binding
Future<void> initServices() async {
  await Get.putAsync(() => NetworkMonitor().init());
  await Get.putAsync(() => LocationService().init());
  await Get.putAsync(() => RootDetector().init());
  await Get.putAsync(() => CrashReporter().init());
  // PrintService is lazy-initialized on first use
  Get.lazyPut(() => PrintService());
}
```

---

## Key Algorithms

### 1. Nota Number Generation (Sample)

```
Input: currentDate (yyyy-MM-dd), kelilingan
Output: "{datePrefix}{sequentialSuffix}"

Algorithm:
1. Parse date → extract day (DD)
2. Query tb_sampel WHERE tgl = currentDate → count existing
3. suffix = (count + 1).padLeft(2, '0')
4. return "{dateYYMMDD}{kelilingan}{suffix}"
```

### 2. PKB Number Generation

```
Input: currentDate, sequentialCounter, kelilinganCode, kotaCode
Output: "PKB{YY}{MM}{SSSS}{KEL}{KOTA}"

Algorithm:
1. YY = date.year % 100 (2-digit)
2. MM = date.month.padLeft(2, '0')
3. SSSS = sequentialCounter.padLeft(4, '0')
4. KEL = kelilinganCode
5. KOTA = kotaCode
6. return "PKB$YY$MM$SSSS$KEL$KOTA"
```

### 3. Discount Calculation (used in Calculator and Sales Order)

```
Input: cartItems[], tb_diskon brackets
Output: discountPercentage, discountAmount, netto

Algorithm:
1. bruto = sum(item.jumlah for item in cartItems)
2. totalPoin = sum(item.pointotal for item in cartItems)
3. Query tb_diskon WHERE poindari <= totalPoin AND poinsampai >= totalPoin
4. discountPercentage = matched.diskon (or 0 if no match)
5. discountAmount = floor(bruto * discountPercentage / 100)
6. netto = bruto - discountAmount
```

### 4. Stock Loading Tonage Calculation

```
Input: produkId, dus, pcs
Output: tonage (double)

Algorithm:
1. product = lookupProduct(produkId) from local DB
2. totalDus = dus + (pcs / product.isipeti)
3. tonage = totalDus * product.tonage
4. return tonage
```

### 5. Sync Orchestration Order

```
Download sequence (master data):
1. Sales Setting
2. Daerah (areas)
3. Customer
4. Produk
5. Diskon
6. Kelilingan
7. Kendaraan
8. Bank Cust
9. Bank Jual
10. Confirm Sampel

Upload sequence (transactions):
1. Orders (tb_order + tb_order_detail)
2. Samples (tb_sampel + tb_sampel_detail + tb_sampel_kdprod)
3. Payments (tb_bayar_tagihan)
4. Attendance (tb_logs)
5. PKB (tb_pkb)
6. Gifts
7. Competitor
8. Rider Costs (tb_biaya_rider + tb_biaya_rider_rinci)
9. Visit Changes (tb_ubahkunjung + tb_ubahkunjung_detail)
10. Stock Loading
11. Route Time (tb_sales_rekap)
```

### 6. Network Monitor Debounce

```
Input: stream of connectivity change events
Output: stable connectivity state after debounce

Algorithm:
1. On each connectivity change event:
   a. Cancel existing debounce timer (if any)
   b. Start new timer with 5-second delay
   c. When timer fires, emit the current connectivity state to all listeners
2. This ensures rapid fluctuations (>3 changes in 10s) produce only one notification
```

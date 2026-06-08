# Implementation Plan: UI Matching Native

## Overview

Transform the Flutter app's modern Material 3 styling into a pixel-accurate replica of the native Android Java app's UI. The implementation follows a bottom-up approach: first establish the theme foundation (colors, fonts, theme), then build shared widgets encoding native layout patterns, migrate assets, and finally rewrite screens one-by-one using the shared components.

All changes are purely presentational — no business logic, state management, or data layer modifications.

## Tasks

- [x] 1. Foundation: Color constants, font definitions, and theme rewrite
  - [x] 1.1 Create NativeColors constants file
    - Create `lib/app/native_colors.dart` with all static color constants matching native `colors.xml`
    - Include primary (#008577), primaryDark (#00574B), accent (#388E3C), headerGreen (#228B22), backgroundGray (#D3D3D3), versionGold (#FFD31D), hintGray (#9E9E9E), text colors, and all menu card tint colors
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9_

  - [x] 1.2 Create NativeFonts text styles file
    - Create `lib/app/native_fonts.dart` with static TextStyle factory methods
    - Implement: appTitle (Adamina 34sp white), toolbarTitle (Roboto Bold 25sp white), subtitle (Roboto Bold 25sp #228B22), label (Roboto Regular 16sp), summaryText (Roboto Regular 13sp), spinnerItem (Roboto Light 14sp), paymentLabel (Nunito Sans Regular 13sp #5F6368), paymentValue (Nunito Sans SemiBold 14sp #202124), paymentValueBold (Nunito Sans Bold 15sp #202124), paymentTitle (Nunito Sans Bold 16sp #202124), paymentSection (Nunito Sans Bold 12sp uppercase #008577), paymentTotal (Nunito Sans Bold 18sp #008577)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8_

  - [x] 1.3 Rewrite AppTheme with native theme configuration
    - Rewrite `lib/app/theme.dart` to use `useMaterial3: false`, explicit NativeColors, NativeFonts
    - Set primaryColor, colorScheme, scaffoldBackgroundColor, fontFamily Roboto
    - Configure appBarTheme (backgroundColor headerGreen, toolbarHeight 35, centerTitle, titleTextStyle toolbarTitle)
    - Configure card, input decoration, button, and switch themes matching native styling
    - Remove darkTheme, force ThemeMode.light
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8_

  - [ ]* 1.4 Write widget tests for theme, colors, and fonts
    - Create `test/app/native_colors_test.dart` verifying hex constants
    - Create `test/app/theme_test.dart` verifying ThemeData properties (primary color, appBar height, font family)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 2.4, 2.5, 2.6, 2.7, 2.8_

- [x] 2. Asset migration: fonts, icons, and pubspec configuration
  - [x] 2.1 Add font files and configure pubspec.yaml
    - Copy Adamina-Regular.ttf, Roboto-Regular.ttf, Roboto-Bold.ttf, Roboto-Light.ttf, NunitoSans-Regular.ttf, NunitoSans-SemiBold.ttf, NunitoSans-Bold.ttf into `assets/fonts/`
    - Add font family declarations in `pubspec.yaml` for Adamina, Roboto (Regular/Bold/Light), NunitoSans (Regular/SemiBold/Bold)
    - Remove google_fonts dependency for these three families if present
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 2.2 Migrate native drawable PNG assets
    - Copy all PNG icons into `assets/images/`: ic_absensi.png, ic_salesorder.png, ic_tagihan.png, ic_kompetitor.png, ic_sampel.png, ic_samplev3.png, ic_pkb.png, ic_loyalty.png, ic_muat.png, ic_waktu_keliling.png, ic_calc.png, ic_laporan.png, ic_setting.png, ic_scan.png, target.png, nota.png, sync2.png, phone_call.png, phone_chat.png, phone_contact.png, ribbon.png, logo.jpg, ic_lock.png
    - Register assets in `pubspec.yaml` under flutter > assets
    - _Requirements: 13.1, 13.3_

  - [x] 2.3 Copy native launcher icons to Android mipmap directories
    - Copy ic_launcher.webp, ic_launcher_round.webp, ic_launcher_foreground.webp into appropriate `android/app/src/main/res/mipmap-*` directories (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)
    - Verify adaptive icon XML configuration
    - _Requirements: 3.1, 3.2, 3.3_

- [x] 3. Checkpoint - Foundation verification
  - Ensure fonts load correctly, theme applies without errors, and all assets are registered. Run `flutter pub get` and `flutter build apk --debug` to validate. Ask the user if questions arise.

- [x] 4. Shared widgets: NativeToolbar, NativeMenuCard, NativeBorderedSection
  - [x] 4.1 Create NativeToolbar widget
    - Create `lib/presentation/shared/native_toolbar.dart`
    - 35dp height Container with #228B22 background, centered white text at 25sp (Roboto Bold)
    - Accept title string parameter
    - _Requirements: 7.1, 1.4, 1.6_

  - [x] 4.2 Create NativeMenuCard widget
    - Create `lib/presentation/shared/native_menu_card.dart`
    - Card with 8dp corner radius, 8dp elevation, 16dp margin
    - Inner content area 120dp x 93dp containing 75dp x 70dp icon Image.asset and 16sp bold label
    - Accept tint color, icon asset path, label, and onTap callback
    - Include errorBuilder fallback for missing assets
    - _Requirements: 6.4, 6.5, 6.6, 6.7_

  - [x] 4.3 Create NativeBorderedSection widget
    - Create `lib/presentation/shared/native_bordered_section.dart`
    - Bordered container with rounded corners and #008577 stroke
    - Optional floating label positioned at top-left with white background, colorPrimary text at 12sp
    - 10dp vertical margin between sections
    - _Requirements: 19.1, 19.2, 19.3_

  - [ ]* 4.4 Write widget tests for NativeToolbar, NativeMenuCard, NativeBorderedSection
    - Create `test/presentation/shared/native_toolbar_test.dart` verifying height, color, text style
    - Create `test/presentation/shared/native_menu_card_test.dart` verifying dimensions and tint
    - Create `test/presentation/shared/native_bordered_section_test.dart` verifying border and floating label
    - _Requirements: 7.1, 6.4, 6.5, 19.1, 19.2_

- [x] 5. Shared widgets: NativeFormWidgets, NativeTableHeader, NativeEntryScaffold
  - [x] 5.1 Create NativeFormWidgets
    - Create `lib/presentation/shared/native_form_widgets.dart`
    - NativeSpinner: bordered dropdown matching bg_spinner with arrow indicator
    - NativeTextField: outlined border with #008577 stroke, #9e9e9e hint, OutlinedBox.Dense style
    - NativeAutocomplete: green background (#228B22) with white text, 130dp x 28dp
    - NativeSwitch: Material Switch widget
    - NativeButton: standard button with 200dp x 50dp default sizing
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6_

  - [x] 5.2 Create NativeTableHeader widget
    - Create `lib/presentation/shared/native_table_header.dart`
    - Row container with #228B22 background cells, white 16sp text centered, 1dp right margin between columns
    - Accept list of TableColumnDef (title + width)
    - Create TableColumnDef model class
    - Support -1dp top margin for seamless border with list below
    - _Requirements: 16.1, 16.5, 7.5_

  - [x] 5.3 Create NativeEntryScaffold widget
    - Create `lib/presentation/shared/native_entry_scaffold.dart`
    - Compose: NativeToolbar → subtitle section → heading section (scan button 55dp x 55dp, area autocomplete, customer spinner 125dp, nota/date labels) → phone section (two rows with phone icons 24dp) → data table slot → summary footer → button bar slot
    - Accept parameters for title, subtitle, table widget, summary data, button bar widget
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

  - [x] 5.4 Create NativeMenuItem model
    - Create `lib/presentation/shared/native_menu_item.dart` with label, iconAsset, tintColor, route fields
    - Create a static list of all dashboard menu items with their native colors and icons
    - _Requirements: 6.6, 6.7_

  - [ ]* 5.5 Write widget tests for NativeFormWidgets and NativeTableHeader
    - Create `test/presentation/shared/native_form_widgets_test.dart` verifying border colors, hint styles, dimensions
    - Create `test/presentation/shared/native_table_header_test.dart` verifying background, text, column widths
    - _Requirements: 15.1, 15.2, 15.3, 16.1, 16.5_

- [x] 6. Checkpoint - Shared widgets verification
  - Ensure all shared widgets compile and render correctly. Run widget tests. Ask the user if questions arise.

- [x] 7. Screen rewrite: Splash and Login
  - [x] 7.1 Rewrite Splash screen
    - Display native logo.jpg as centered tiled background pattern matching loginbackground.xml bitmap
    - Show app name in Adamina 34sp inside a dark CardView with 8dp corner radius
    - Navigate to login or settings after splash duration
    - _Requirements: 4.1, 4.2_

  - [x] 7.2 Rewrite Login screen
    - Tiled logo background matching loginbackground.xml
    - App name card: Adamina 34sp white text, cardview_dark_background tint, 16dp margin, 8dp corner radius
    - Version ribbon: 70dp x 70dp, top-right corner, ribbon.png asset, gold (#ffd31d) rotated text
    - Login_Card: 270dp height, User spinner (NativeBorderedSection + NativeSpinner), Password field (NativeTextField, edittext_background border), Login button, 20dp horizontal margin
    - "Ganti Koneksi" switch below login card
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7_

  - [ ]* 7.3 Write golden test for Login screen
    - Create `test/presentation/login/login_view_golden_test.dart`
    - Capture golden screenshot and verify key visual elements
    - _Requirements: 5.1, 5.2, 5.3, 5.4_

- [x] 8. Screen rewrite: Dashboard/Menu
  - [x] 8.1 Rewrite Dashboard screen
    - ScrollView with #D3D3D3 background
    - App name card at top: Adamina font, dark background tint, 8dp corner radius, 50dp horizontal padding
    - Version ribbon: 70dp x 70dp top-right, gold version text
    - 2-column GridView with NativeMenuCard widgets, 8 rows, using NativeMenuItem list
    - Apply correct tint colors per menu item from NativeColors
    - Use PNG icons from assets/images/
    - Wire onTap to navigate to corresponding screens
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 14.3, 14.4_

  - [ ]* 8.2 Write golden test for Dashboard screen
    - Create `test/presentation/dashboard/dashboard_view_golden_test.dart`
    - Verify grid layout, card tint colors, icon presence
    - _Requirements: 6.1, 6.4, 6.6_

- [x] 9. Screen rewrite: Settings
  - [x] 9.1 Rewrite Settings screen
    - NativeToolbar titled "Setting Program" inside ScrollView
    - "Konfigurasi Umum" NativeBorderedSection with paired switch toggle rows (horizontal arrangement, two per row)
    - All switch toggles: Tanggal Test, Cetak SO, Lokasi Listener, Cetak Nota, Tampil Tagihan, Cetak Setoran, Tampil Nota, Cetak Nota harus Bayar, Tampil SO, Cetak PKB, API Dev, Tes Barang Turun, Lock Barang, Histori Poin, Tampil Minta Muat, Cetak Tagihan, Main Server, Cetak Kompetitor, Sampel Mkt, Cetak Denominasi, PKB NT
    - "Konfigurasi No HP" NativeBorderedSection: label, number input (230dp, max 12 digits), "Simpan No HP" button (200dp x 50dp)
    - "Konfigurasi Buka Simpan Permanen Biaya" section: date input + "Buka Kunci Biaya" button
    - "Konfigurasi Kelilingan" section below biaya section
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 14.1, 14.2_

- [x] 10. Screen rewrite: Sync/Transfer Data
  - [x] 10.1 Rewrite Sync screen
    - NativeToolbar titled "Transfer Data Pusat" inside ScrollView
    - Date and Nopol row at top with 50dp top margin, centered
    - "Sinkron Data" NativeBorderedSection with floating label: vertically stacked buttons (Sync Sales Order, Sync Customer Target, Sync Customer Non Target, Sync Kendaraan, Sync Produk, Sync Bank, Sync Kode Kota, Sync User Login)
    - "Perubahan Versi" NativeBorderedSection: Update Aplikasi, Eksekusi Perintah, conditional promo sync buttons
    - 20dp horizontal margin, centered gravity
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [x] 11. Checkpoint - Core screens verification
  - Ensure splash, login, dashboard, settings, and sync screens compile and render. Run golden tests if available. Ask the user if questions arise.

- [x] 12. Screen rewrite: Sales Order Entry
  - [x] 12.1 Rewrite Sales Order Entry screen
    - Use NativeEntryScaffold with title "PENJUALAN", subtitle from controller
    - ScrollView with fillViewport
    - Heading: scan button (55dp, ic_scan tinted #228B22), area autocomplete (NativeAutocomplete), customer spinner (NativeSpinner 125dp), nota/date labels, "Poin Hadiah" row
    - Horizontally scrollable table with NativeTableHeader: No (35dp), Produk (70dp), Qty (80dp), Harga (60dp), Jumlah (100dp), Poin (50dp), Qty BS (80dp), Sebab BS (100dp), Kodeprod BS (100dp), Expdate BS (100dp), Keterangan Sebab BS (300dp)
    - List height 140dp with bg_key selection highlight
    - Summary in bordered container (bg_border2): left (Jml Item, Jml Poin), right (Subtotal, Diskon, Total) at 13sp
    - Button bar: Tambah, Simpan, Hapus, Cetak, Kirim
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

  - [ ]* 12.2 Write golden test for Sales Order Entry screen
    - Create `test/presentation/sales_order/sales_order_entry_golden_test.dart`
    - Verify table headers, heading section, summary layout
    - _Requirements: 8.3, 8.5, 7.5_

- [x] 13. Screen rewrite: Attendance (Absensi)
  - [x] 13.1 Rewrite Attendance screen
    - NativeToolbar titled "PENJUALAN", subtitle "Absensi" green 25sp
    - Pull-to-refresh wrapper (RefreshIndicator)
    - Vehicle plate spinner (NativeSpinner, 120dp width, 90dp height) and kilometer input (NativeTextField, 200dp, max 11 chars, hint "Kilometer Kendaraan") arranged horizontally
    - BBM switch toggle and "Absen!" button (white text) horizontally centered
    - Photo area: 300dp x 300dp Image widget, status text "Status Absen Foto", "Upload foto" button
    - CircularProgressIndicator during loading
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6_

- [x] 14. Screen rewrite: Sample Entry
  - [x] 14.1 Rewrite Sample Entry screen
    - Use NativeEntryScaffold pattern with appropriate title/subtitle
    - Table columns: No (35dp), Produk (70dp), Qty (80dp), Harga (60dp), Jumlah (100dp), Turun (90dp), Kategori (100dp), Poin (50dp)
    - Communication section: refresh/sync button (50dp x 50dp, sync drawable), lock button (50dp x 50dp, ic_lock tinted #228B22, initially hidden)
    - Summary footer: "Total Disk (%)" alongside Jml Item and Jml Poin on left side
    - _Requirements: 18.1, 18.2, 18.3, 7.1, 7.2, 7.5, 7.6_

- [x] 15. Screen rewrite: Payment
  - [x] 15.1 Rewrite Payment screen with Nunito Sans typography
    - Apply NativeFonts.paymentLabel for labels (Nunito Sans Regular 13sp #5F6368)
    - Apply NativeFonts.paymentValue for values (Nunito Sans SemiBold 14sp #202124)
    - Apply NativeFonts.paymentValueBold for bold values (Nunito Sans Bold 15sp #202124)
    - Apply NativeFonts.paymentTitle for titles (Nunito Sans Bold 16sp #202124)
    - Apply NativeFonts.paymentSection for section labels (Nunito Sans Bold 12sp uppercase #008577, 0.05 letter spacing)
    - Apply NativeFonts.paymentTotal for totals (Nunito Sans Bold 18sp #008577)
    - Primary button: rounded, white text, 44dp min height (bg_btn_primary_rounded)
    - Secondary button: rounded outline, #5F6368 text, 44dp min height (bg_btn_outline_rounded)
    - _Requirements: 17.1, 17.2, 17.3, 17.4, 17.5, 17.6, 17.7, 17.8_

- [x] 16. Screen rewrite: Remaining entry screens (Billing, Gift, Competitor, Rider Cost, PKB)
  - [x] 16.1 Rewrite remaining entry screens using NativeEntryScaffold
    - Apply NativeEntryScaffold to Billing, Gift, Competitor, Rider Cost, and PKB entry views
    - Each screen: NativeToolbar, subtitle, heading section with customer/nota selectors, NativeTableHeader with screen-specific columns, summary footer, button bar
    - Ensure horizontal scroll for wide tables
    - Apply bg_key selection highlight on list items
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3_

- [x] 17. Screen rewrite: Rekap screens
  - [x] 17.1 Rewrite all Rekap screens (SO, Nota, Tagihan, PKB, Hadiah, Kompetitor)
    - Each Rekap screen: NativeToolbar with title, subtitle, search/filter area
    - Scrollable list/table with NativeTableHeader (forest green bg, white text)
    - Single-choice selection mode with bg_key highlight on tap
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 16.1, 16.2, 16.4_

- [x] 18. Navigation flow and wiring
  - [x] 18.1 Wire navigation flow matching native app
    - App launch → Settings (if no server configured) → Login → Dashboard
    - Dashboard menu card taps → correct Entry_Screen or Rekap_Screen via GetX routing
    - Preserve back navigation matching native activity stack behavior
    - Verify all routes from NativeMenuItem list connect to correct screens
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

  - [ ]* 18.2 Write integration test for navigation flow
    - Test: settings → login → dashboard → entry screen transitions
    - Verify splash displays before login
    - _Requirements: 14.1, 14.2, 14.3, 14.4_

- [x] 19. Final checkpoint - Full UI verification
  - Ensure all screens compile, all assets load, theme applies consistently. Run `flutter build apk --debug` successfully. Run all widget and golden tests. Ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- No property-based tests are included — this feature is purely UI rendering with no algorithmic logic
- Widget tests verify static styling properties; golden tests verify visual regression
- All shared widgets should be used consistently across screen rewrites to minimize duplication
- The NativeEntryScaffold significantly reduces per-screen rewrite effort for entry screens
- Font files must be sourced from the native Android project's assets directory
- PNG icons must be extracted from the native app's drawable-hdpi or drawable-xxhdpi directories

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1", "1.2", "2.1", "2.2", "2.3"] },
    { "id": 1, "tasks": ["1.3", "1.4"] },
    { "id": 2, "tasks": ["4.1", "4.2", "4.3", "5.4"] },
    { "id": 3, "tasks": ["5.1", "5.2", "5.3", "4.4"] },
    { "id": 4, "tasks": ["5.5"] },
    { "id": 5, "tasks": ["7.1", "7.2", "8.1", "9.1", "10.1"] },
    { "id": 6, "tasks": ["7.3", "8.2", "12.1", "13.1", "14.1", "15.1", "16.1", "17.1"] },
    { "id": 7, "tasks": ["12.2", "18.1"] },
    { "id": 8, "tasks": ["18.2"] }
  ]
}
```

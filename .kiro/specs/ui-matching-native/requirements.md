# Requirements Document

## Introduction

The irasasales Flutter app has been migrated from a native Android Java app. While all business logic is functional, the Flutter UI uses Material 3 modern styling rather than matching the native Android XML layouts. This feature spec defines requirements to make the Flutter UI visually identical to the native Android app so that users experience a seamless transition from the native to the Flutter version.

The native app uses a consistent visual language: forest green (#228B22) toolbar headers, a teal primary color (#008577), custom fonts (Adamina, Roboto, Nunito Sans), and a card-based dashboard grid on a light gray background. Each screen follows a pattern of a colored toolbar title bar, subtitle section in green text, and data-entry or list areas below.

## Glossary

- **Flutter_App**: The irasasales Flutter application being modified to match the native UI
- **Native_App**: The original Android Java application with XML layouts serving as the reference design
- **Theme_Engine**: The Flutter ThemeData and color scheme configuration that controls app-wide colors, fonts, and widget styling
- **Toolbar_Header**: The 35dp green (#228B22) bar at the top of each screen displaying the screen title in white text at 25sp
- **Dashboard_Grid**: The 2-column GridLayout of CardView items on the menu screen, each containing an icon and label
- **Login_Card**: The white CardView containing user spinner, password field, and login button on the login screen
- **Settings_Screen**: The configuration screen (activity_setting.xml) with general settings switches and IP/port configuration
- **Sync_Screen**: The data transfer screen with sync buttons grouped in bordered sections
- **Entry_Screen**: Any screen used for data entry (Sales Order, Sample, PKB, Payment, etc.) following the pattern of header, customer selector, data table, and summary footer
- **Rekap_Screen**: Any screen showing a summary/recap list of previously entered data
- **App_Icon**: The launcher icon (ic_launcher) displayed on the device home screen
- **Splash_Screen**: The initial loading screen shown on app startup before the login screen
- **Native_Drawable**: Image or XML drawable assets from the native app's drawable directories
- **Color_Scheme**: The set of primary (#008577), primaryDark (#00574B), accent (holo_green_dark), header green (#228B22), and background colors used throughout the native app

## Requirements

### Requirement 1: Global Color Scheme Matching

**User Story:** As a user, I want the Flutter app to use the same colors as the native app, so that the app looks identical after migration.

#### Acceptance Criteria

1. THE Theme_Engine SHALL use #008577 as the primary color
2. THE Theme_Engine SHALL use #00574B as the primary dark color
3. THE Theme_Engine SHALL use holo_green_dark (#388E3C) as the accent color
4. THE Theme_Engine SHALL use #228B22 (forest green) as the Toolbar_Header background color across all screens
5. THE Theme_Engine SHALL use #d3d3d3 (light gray) as the Dashboard_Grid screen background color
6. THE Theme_Engine SHALL use #ffffff (white) as the default text on Toolbar_Header elements
7. THE Theme_Engine SHALL use #228B22 as the subtitle text color on Entry_Screen views
8. THE Theme_Engine SHALL use #ffd31d (gold) as the version ribbon text color on both login and menu screens
9. WHEN a CardView uses a specific background tint in the native layout, THE Flutter_App SHALL apply the same hex color to the corresponding Flutter card widget

### Requirement 2: Global Font Matching

**User Story:** As a user, I want the Flutter app to use the same fonts as the native app, so that text appears identical.

#### Acceptance Criteria

1. THE Flutter_App SHALL include and use the Adamina font family for the app title text on the login and menu screens
2. THE Flutter_App SHALL include and use the Roboto font family (Regular, Bold, Light weights) for general UI text
3. THE Flutter_App SHALL include and use the Nunito Sans font family (Regular, SemiBold, Bold weights) for payment popup and styled label text
4. THE Flutter_App SHALL apply 34sp font size with Adamina family for the app title text
5. THE Flutter_App SHALL apply 25sp font size for Toolbar_Header title text and subtitle section text
6. THE Flutter_App SHALL apply 16sp font size for standard label and form field text
7. THE Flutter_App SHALL apply 13sp font size for summary footer text (Jml Item, Subtotal, Total lines)
8. THE Flutter_App SHALL apply 14sp font size for spinner and autocomplete text items

### Requirement 3: App Icon and Launcher Assets

**User Story:** As a user, I want the Flutter app to show the same app icon as the native app, so that I recognize the app on my device.

#### Acceptance Criteria

1. THE Flutter_App SHALL use the native ic_launcher.webp, ic_launcher_round.webp, and ic_launcher_foreground.webp assets in the Android mipmap directories (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)
2. THE Flutter_App SHALL display the same launcher icon on iOS using equivalent asset catalog entries
3. THE Flutter_App SHALL preserve the adaptive icon foreground layer from the native app

### Requirement 4: Splash Screen Matching

**User Story:** As a user, I want the Flutter app splash screen to look the same as the native app's startup appearance, so that the launch experience is seamless.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the native logo.jpg as the splash screen background using a centered tiled pattern matching the loginbackground.xml bitmap configuration
2. THE Flutter_App SHALL show the app name in Adamina font at 34sp inside a dark CardView with 8dp corner radius during splash, matching the native login header card

### Requirement 5: Login Screen Layout

**User Story:** As a user, I want the login screen in Flutter to look identical to the native login screen, so that I can log in with the same familiar interface.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the login screen with a tiled logo background matching the native loginbackground.xml pattern
2. THE Flutter_App SHALL display a version ribbon (70dp x 70dp) positioned at the top-right corner of the app name card with gold (#ffd31d) version text rotated -315 degrees, using the native ribbon.png asset
3. THE Flutter_App SHALL display the app name in Adamina font at 34sp with white text inside a dark CardView (cardview_dark_background tint) with 16dp margin and 8dp corner radius
4. THE Flutter_App SHALL display a Login_Card (270dp height) containing: a User spinner with outlined border labeled "User", a password TextInputEditText with outlined border labeled "Password", and a Login button, all with 20dp horizontal margin
5. THE Flutter_App SHALL display a "Ganti Koneksi" switch below the Login_Card for server connection toggling
6. THE Flutter_App SHALL use the CustomTilStyle outlined box dense style for the password input field with hint color #9e9e9e and box stroke color matching colorPrimary (#008577)
7. WHEN the user spinner section uses the edittext_background drawable border, THE Flutter_App SHALL render an outlined border with the same stroke color and corner radius

### Requirement 6: Menu/Dashboard Screen Layout

**User Story:** As a user, I want the menu screen in Flutter to look identical to the native dashboard, so that I can navigate the app with the same familiar grid layout.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the dashboard inside a ScrollView with a light gray (#d3d3d3) background matching the native activity_menu.xml
2. THE Flutter_App SHALL display the app name card at the top with Adamina font, dark background tint, 8dp corner radius, and 50dp horizontal padding, matching the native layout
3. THE Flutter_App SHALL display a version ribbon (70dp x 70dp) at the top-right of the app name card section with gold version text
4. THE Flutter_App SHALL display menu items in a 2-column grid layout with 8 rows, each cell being a CardView with 8dp corner radius, 8dp elevation, and 16dp margin on all sides
5. THE Flutter_App SHALL render each menu card with a 120dp x 93dp inner content area containing a 75dp x 70dp icon image and a 16sp bold text label centered below the icon
6. THE Flutter_App SHALL apply the following background tint colors to menu cards in order: Nota Kuning (#f5fcc1), Tagihan (#dcd6f7), Sales Order (#f6eedf), Sinkron (#ffb6b9), Absensi (#BCAAA4), Waktu Keliling (#daa592), Minta Muat (#f9f3f3), Kompetitor (#ffd5ab), Sampel (#e9b0df), Sampel Mkt (#38A3A5), Customer/PKB (#b6e6bd), Hadiah Poin (#8BBCCC), Target (#bbded6), and remaining cards with their native tint colors
7. THE Flutter_App SHALL use native drawable PNG icons (nota.png, ic_tagihan.png, ic_salesorder.png, sync2.png, ic_absensi.png, ic_waktu_keliling.png, ic_muat.png, ic_kompetitor.png, ic_sampel.png, ic_samplev3.png, ic_pkb.png, ic_loyalty.png, target.png, etc.) as menu card icons

### Requirement 7: Entry Screen Common Layout Pattern

**User Story:** As a user, I want all data entry screens (Sales Order, Sample, PKB, Payment, Billing, Gift, Competitor, Rider Cost, etc.) to match the native layout, so that the workflow feels identical.

#### Acceptance Criteria

1. THE Flutter_App SHALL display a Toolbar_Header (35dp height) with forest green (#228B22) solid background and white centered title text at 25sp for all Entry_Screen views
2. THE Flutter_App SHALL display a subtitle section below the toolbar with text at 25sp in forest green (#228B22) color, matching the native subJudul pattern
3. THE Flutter_App SHALL display a heading section containing: a scan button (55dp x 55dp, ic_scan.png tinted #228B22), an area autocomplete (130dp width, 28dp height, bg_edittext green background with white text), a customer spinner (125dp width, bg_spinner background), and nota/date info labels
4. THE Flutter_App SHALL display a communication section with two phone number rows, each showing "No Telp" label, phone number text (130dp width, 14sp bold), and phone_call/phone_chat/phone_contact icons (24dp x 24dp each with 5dp start margin)
5. THE Flutter_App SHALL display data tables with column headers using the forest green (#228B22) background (bg_judul), white text at 16sp centered, with column widths matching the native layout (No: 35dp, Produk: 70dp, Qty: 80dp, Harga: 60-70dp, Jumlah: 100dp)
6. THE Flutter_App SHALL display a summary footer section with left-aligned item counts (Jml Item, Jml Poin) and right-aligned totals (Subtotal, Diskon, Total) at 13sp font size
7. THE Flutter_App SHALL display a bottom button bar with action buttons (Tambah, Simpan, Hapus, Cetak, Kirim) matching native positioning and styling

### Requirement 8: Sales Order Entry Screen Specifics

**User Story:** As a user, I want the Sales Order entry screen to match the native layout exactly, including the additional BS (Barang Substitusi) columns.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the Sales Order screen inside a ScrollView with fillViewport enabled, matching activity_sales_order.xml
2. THE Flutter_App SHALL display a "Poin Hadiah" info row below the date row in the heading section
3. THE Flutter_App SHALL display additional table columns for Poin (50dp), Qty BS (80dp), Sebab BS (100dp), Kodeprod BS (100dp), Expdate BS (100dp), and Keterangan Sebab BS (300dp) in a horizontally scrollable table
4. THE Flutter_App SHALL display the data list (list_keranjang_order) with a fixed height of 140dp and the bg_key drawable as list item selector highlight
5. THE Flutter_App SHALL display the summary section inside a bordered container (bg_border2 background) with 5dp margin and 10dp padding, splitting info into left column (Jml Item, Jml Poin) and right column (Subtotal, Diskon, Total)

### Requirement 9: Settings Screen Layout

**User Story:** As a user, I want the Settings screen in Flutter to look identical to the native settings, so that I can configure the app with the same familiar interface.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the Settings screen inside a ScrollView with a Toolbar_Header titled "Setting Program"
2. THE Flutter_App SHALL display a "Konfigurasi Umum" section with bordered background (edittext_background) containing paired rows of switch toggles, each row having two label-switch pairs arranged horizontally with specific margin spacing matching the native layout
3. THE Flutter_App SHALL include toggle switches for: Tanggal Test, Cetak SO, Lokasi Listener, Cetak Nota, Tampil Tagihan, Cetak Setoran, Tampil Nota, Cetak Nota harus Bayar, Tampil SO, Cetak PKB, API Dev, Tes Barang Turun, Lock Barang, Histori Poin, Tampil Minta Muat, Cetak Tagihan, Main Server, Cetak Kompetitor, Sampel Mkt, Cetak Denominasi, and PKB NT
4. THE Flutter_App SHALL display a "Konfigurasi No HP" section with bordered background containing a "No HP" label, a number input field (230dp width, max 12 digits), and a "Simpan No HP" button (200dp width, 50dp height)
5. THE Flutter_App SHALL display a "Konfigurasi Buka Simpan Permanen Biaya" section with a date input field and "Buka Kunci Biaya" button
6. THE Flutter_App SHALL display a "Konfigurasi Kelilingan" section below the biaya section

### Requirement 10: Sync Screen Layout

**User Story:** As a user, I want the Sync/Transfer Data screen in Flutter to look identical to the native sync screen, so that I can synchronize data with the same familiar interface.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the Sync screen inside a ScrollView with a Toolbar_Header titled "Transfer Data Pusat"
2. THE Flutter_App SHALL display a date and vehicle plate number (Nopol) row at the top with 50dp top margin, horizontally centered
3. THE Flutter_App SHALL display a "Sinkron Data" bordered group (edittext_background) with a floating label ("Sinkron Data" in colorPrimary, 12sp, on white background) containing vertically stacked buttons: Sync Sales Order, Sync Customer Target, Sync Customer Non Target, Sync Kendaraan, Sync Produk, Sync Bank, Sync Kode Kota, Sync User Login
4. THE Flutter_App SHALL display a "Perubahan Versi" bordered group below with buttons: Update Aplikasi, Eksekusi Perintah, and conditionally visible promo sync buttons
5. THE Flutter_App SHALL apply 20dp horizontal margin and centered gravity to the sync button groups

### Requirement 11: Attendance (Absensi) Screen Layout

**User Story:** As a user, I want the Attendance screen in Flutter to match the native layout, so that I can record attendance with the same interface.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the Attendance screen with a Toolbar_Header titled "PENJUALAN" and subtitle "Absensi" in green (#228B22) at 25sp
2. THE Flutter_App SHALL wrap the content in a SwipeRefreshLayout equivalent (pull-to-refresh)
3. THE Flutter_App SHALL display a vehicle plate spinner (120dp width, 90dp height with bg_spinner) and a kilometer input field (200dp width, outlined box dense style, max 11 characters, hint "Kilometer Kendaraan") arranged horizontally
4. THE Flutter_App SHALL display a BBM switch toggle and "Absen!" button with white text arranged horizontally and centered
5. THE Flutter_App SHALL display a photo area (300dp x 300dp ImageView) with a status text ("Status Absen Foto") and an "Upload foto" button below it
6. THE Flutter_App SHALL display a centered ProgressBar indicator during loading operations

### Requirement 12: Rekap Screens Common Layout

**User Story:** As a user, I want all recap/summary screens (Rekap SO, Rekap Nota, Rekap Tagihan, Rekap PKB, Rekap Hadiah, Rekap Kompetitor) to match their native layouts.

#### Acceptance Criteria

1. THE Flutter_App SHALL display Rekap_Screen views with a Toolbar_Header and subtitle matching the native pattern
2. THE Flutter_App SHALL display a search/filter area at the top matching native filter layouts
3. THE Flutter_App SHALL display data in a scrollable list or table with column headers using the forest green bg_judul background and white text
4. WHEN a rekap item is selected, THE Flutter_App SHALL highlight the item using the bg_key drawable selector pattern (matching the native listSelector behavior)

### Requirement 13: Native Drawable Assets Migration

**User Story:** As a developer, I want all native drawable assets copied into the Flutter project, so that the Flutter UI uses the same icons and images.

#### Acceptance Criteria

1. THE Flutter_App SHALL include all PNG icon assets from the native drawable folder (ic_absensi.png, ic_salesorder.png, ic_tagihan.png, ic_kompetitor.png, ic_sampel.png, ic_samplev3.png, ic_pkb.png, ic_loyalty.png, ic_muat.png, ic_waktu_keliling.png, ic_calc.png, ic_laporan.png, ic_setting.png, ic_scan.png, target.png, nota.png, sync2.png, phone_call.png, phone_chat.png, phone_contact.png, ribbon.png, logo.jpg) in the Flutter assets directory
2. THE Flutter_App SHALL include XML-defined drawables converted to equivalent Flutter decoration or widget representations (bg_judul as solid #228B22, bg_edittext, bg_spinner, edittext_background as outlined border, bg_border2 as bordered box, bg_key as selection highlight)
3. THE Flutter_App SHALL use density-appropriate asset resolution for icons on different screen densities

### Requirement 14: Navigation Flow Matching

**User Story:** As a user, I want the navigation flow in Flutter to match the native app exactly, so that I can navigate between screens the same way.

#### Acceptance Criteria

1. WHEN the app launches, THE Flutter_App SHALL show the Settings_Screen (IP/Port configuration) if no server connection is configured, before displaying the login screen
2. WHEN server configuration is saved, THE Flutter_App SHALL navigate to the login screen
3. WHEN the user logs in successfully, THE Flutter_App SHALL navigate to the Dashboard_Grid (menu) screen
4. WHEN a menu card is tapped, THE Flutter_App SHALL navigate to the corresponding Entry_Screen or Rekap_Screen matching the native app's navigation targets
5. THE Flutter_App SHALL preserve the back navigation behavior matching the native app's activity stack

### Requirement 15: Input Field and Form Widget Styling

**User Story:** As a user, I want form inputs (spinners, text fields, switches) in Flutter to look the same as the native app, so that data entry feels identical.

#### Acceptance Criteria

1. THE Flutter_App SHALL style dropdown/spinner widgets with the bg_spinner drawable appearance (bordered dropdown with arrow indicator)
2. THE Flutter_App SHALL style text input fields with the edittext_background appearance (outlined border with colorPrimary stroke) using the CustomTilStyle equivalent (OutlinedBox.Dense, hint color #9e9e9e, box stroke colorPrimary)
3. THE Flutter_App SHALL style autocomplete text fields matching the bg_edittext appearance (colored background with white text, 130dp width, 28dp height)
4. THE Flutter_App SHALL use Material SwitchMaterial equivalent widgets for all toggle switches
5. THE Flutter_App SHALL style buttons matching native Button appearance with default Material styling and specified dimensions (standard 200dp width, 50dp height for primary actions)
6. THE Flutter_App SHALL apply 14sp font size with Roboto Light for spinner item text matching the CustomSpinnerTextStyle

### Requirement 16: Table and List Widget Styling

**User Story:** As a user, I want data tables and lists in Flutter to look the same as the native app, so that I can read data with the same visual layout.

#### Acceptance Criteria

1. THE Flutter_App SHALL render table headers with forest green (#228B22) background, white text at 16sp, centered horizontally, with 1dp right margin between columns
2. THE Flutter_App SHALL render table rows in a scrollable list with the bg_key selection highlight when a row is tapped
3. THE Flutter_App SHALL support horizontal scrolling for wide tables (Sales Order, Sample) wrapped in a HorizontalScrollView equivalent
4. THE Flutter_App SHALL use single-choice selection mode for data lists matching the native ListView choiceMode="singleChoice"
5. THE Flutter_App SHALL apply -1dp top margin between the table header and list to create a seamless border appearance

### Requirement 17: Payment Screen Styled Layout

**User Story:** As a user, I want the Payment screen to match the native styled popup/layout with its specific typography and card-based sections.

#### Acceptance Criteria

1. THE Flutter_App SHALL apply Nunito Sans Regular 13sp with color #5F6368 for payment label text (PembayaranLabel style)
2. THE Flutter_App SHALL apply Nunito Sans SemiBold 14sp with color #202124 for payment value text (PembayaranValue style)
3. THE Flutter_App SHALL apply Nunito Sans Bold 15sp with color #202124 for bold payment values (PembayaranValueBold style)
4. THE Flutter_App SHALL apply Nunito Sans Bold 16sp with color #202124 for payment titles (PembayaranTitle style)
5. THE Flutter_App SHALL apply Nunito Sans Bold 12sp uppercase with color #008577 and 0.05 letter spacing for section labels (PembayaranSectionLabel style)
6. THE Flutter_App SHALL apply Nunito Sans Bold 18sp with color #008577 for total value text (PembayaranTotalValue style)
7. THE Flutter_App SHALL use rounded primary button style (bg_btn_primary_rounded) with white text and 44dp minimum height for primary actions
8. THE Flutter_App SHALL use rounded outline button style (bg_btn_outline_rounded) with #5F6368 text and 44dp minimum height for secondary actions

### Requirement 18: Sample Entry Screen Specifics

**User Story:** As a user, I want the Sample entry screens (Sampel and Sampel Mkt) to match their native layouts with the correct table columns and additional controls.

#### Acceptance Criteria

1. THE Flutter_App SHALL display the Sample screen with table columns: No (35dp), Produk (70dp), Qty (80dp), Harga (60dp), Jumlah (100dp), Turun (90dp), Kategori (100dp), Poin (50dp) matching activity_sampel.xml
2. THE Flutter_App SHALL display a refresh/sync button (50dp x 50dp, sync drawable) and a lock button (50dp x 50dp, ic_lock tinted #228B22, initially gone) in the communication section
3. THE Flutter_App SHALL display "Total Disk (%)" in the summary footer alongside Jml Item and Jml Poin on the left side

### Requirement 19: Bordered Section Group Pattern

**User Story:** As a user, I want grouped sections in Flutter (Settings, Sync, Login) to use the same bordered card pattern as the native app.

#### Acceptance Criteria

1. THE Flutter_App SHALL render the edittext_background drawable as a bordered container with rounded corners and colorPrimary stroke for grouping related content
2. THE Flutter_App SHALL render floating section labels (positioned at top-left with white background behind text) in colorPrimary (#008577) at 12sp font size, matching the native "outline label on border" pattern used in Login, Sync, and Settings screens
3. THE Flutter_App SHALL apply 10dp margin between grouped sections vertically

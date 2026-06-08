# Design Document: UI Matching Native

## Overview

This design specifies how to transform the current Flutter app's modern Material 3 styling into a pixel-accurate replica of the native Android Java app's UI. The existing Flutter codebase uses a blue-based color scheme with Google Fonts Outfit and glassmorphic UI patterns that deviate significantly from the native app's forest green toolbar headers, card-based dashboard grid, and outlined form fields.

The approach centers on:
1. A complete theme overhaul replacing the Material 3 seed-based scheme with explicit native color constants
2. A shared widget library that encodes the native layout patterns (toolbar header, bordered sections, entry screen scaffold, table headers)
3. Asset migration from native drawable directories into Flutter's asset system
4. Screen-by-screen view rewrites using the shared widgets to match native XML layouts

The changes are purely presentational — no business logic, state management, or data layer modifications are required.

## Architecture

The design follows a layered approach that minimizes per-screen effort by extracting the native app's recurring visual patterns into reusable components:

```mermaid
graph TD
    A[AppTheme - lib/app/theme.dart] --> B[NativeColors Constants]
    A --> C[NativeFonts TextStyles]
    A --> D[ThemeData Configuration]
    
    E[Shared Widgets - lib/presentation/shared/] --> F[NativeToolbar]
    E --> G[NativeEntryScaffold]
    E --> H[NativeTableHeader]
    E --> I[NativeBorderedSection]
    E --> J[NativeFormWidgets]
    E --> K[NativeMenuCard]
    
    L[Screen Views] --> E
    L --> A
    
    M[Assets - assets/images/] --> L
    N[Fonts - assets/fonts/] --> A
```

**Key Architectural Decisions:**

1. **No dark theme**: The native app has no dark mode. The Flutter app will remove `darkTheme` and force `ThemeMode.light` to match native behavior exactly.

2. **Local font files over google_fonts**: The native app bundles Adamina, Roboto, and Nunito Sans as local assets. The Flutter app will do the same via `pubspec.yaml` font declarations, removing the `google_fonts` dependency for these three families to ensure offline availability and exact weight matching.

3. **Explicit dimensions over responsive scaling**: The native app uses fixed dp values. The Flutter equivalent will use fixed logical pixel values matching the native dp values (1dp = 1 logical pixel in Flutter's device-independent units).

4. **Shared widget extraction**: Rather than duplicating styling code in every screen, common patterns (toolbar, table header, bordered section, form fields) are extracted into a `lib/presentation/shared/` directory.

## Components and Interfaces

### 1. NativeColors (lib/app/native_colors.dart)

Static color constants matching the native `colors.xml`:

```dart
class NativeColors {
  static const Color primary = Color(0xFF008577);
  static const Color primaryDark = Color(0xFF00574B);
  static const Color accent = Color(0xFF388E3C);
  static const Color headerGreen = Color(0xFF228B22);
  static const Color backgroundGray = Color(0xFFD3D3D3);
  static const Color versionGold = Color(0xFFFFD31D);
  static const Color hintGray = Color(0xFF9E9E9E);
  static const Color textOnHeader = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color textBody = Color(0xFF202124);
  
  // Menu card tints
  static const Color notaKuning = Color(0xFFF5FCC1);
  static const Color tagihan = Color(0xFFDCD6F7);
  static const Color salesOrder = Color(0xFFF6EEDF);
  static const Color sinkron = Color(0xFFFFB6B9);
  static const Color absensi = Color(0xFFBCAAA4);
  static const Color waktuKeliling = Color(0xFFDAA592);
  static const Color mintaMuat = Color(0xFFF9F3F3);
  static const Color kompetitor = Color(0xFFFFD5AB);
  static const Color sampel = Color(0xFFE9B0DF);
  static const Color sampelMkt = Color(0xFF38A3A5);
  static const Color customerPkb = Color(0xFFB6E6BD);
  static const Color hadiahPoin = Color(0xFF8BBCCC);
  static const Color target = Color(0xFFBBDED6);
}
```

### 2. NativeFonts (lib/app/native_fonts.dart)

Text style factory matching native `styles.xml` typography:

```dart
class NativeFonts {
  static TextStyle appTitle();       // Adamina 34sp white
  static TextStyle toolbarTitle();   // Roboto Bold 25sp white
  static TextStyle subtitle();       // Roboto Bold 25sp #228B22
  static TextStyle label();          // Roboto Regular 16sp
  static TextStyle summaryText();    // Roboto Regular 13sp
  static TextStyle spinnerItem();    // Roboto Light 14sp
  static TextStyle paymentLabel();   // Nunito Sans Regular 13sp #5F6368
  static TextStyle paymentValue();   // Nunito Sans SemiBold 14sp #202124
  static TextStyle paymentValueBold(); // Nunito Sans Bold 15sp #202124
  static TextStyle paymentTitle();   // Nunito Sans Bold 16sp #202124
  static TextStyle paymentSection(); // Nunito Sans Bold 12sp uppercase #008577
  static TextStyle paymentTotal();   // Nunito Sans Bold 18sp #008577
}
```

### 3. AppTheme (lib/app/theme.dart) - Rewrite

Replace current Material 3 seed-based theme with explicit native colors:

```dart
class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: false,  // Closer to native Material 2 look
    primaryColor: NativeColors.primary,
    colorScheme: ColorScheme.light(
      primary: NativeColors.primary,
      onPrimary: Colors.white,
      secondary: NativeColors.accent,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: NativeColors.headerGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 35,
      centerTitle: true,
      titleTextStyle: NativeFonts.toolbarTitle(),
    ),
    // ... card, input, button themes matching native
  );
}
```

### 4. Shared Widgets (lib/presentation/shared/)

#### NativeToolbar
A 35dp height container with `#228B22` background and centered white 25sp title text. Replaces the Material AppBar for screens that need the exact native toolbar appearance.

#### NativeEntryScaffold
Wraps the common entry screen pattern: toolbar → subtitle → heading section (scan button, area autocomplete, customer spinner, nota/date) → phone section → data table → summary footer → button bar.

#### NativeTableHeader
A row container with `#228B22` background cells, white 16sp text, 1dp right margin between columns. Accepts column definitions with fixed widths.

#### NativeBorderedSection
Renders the `edittext_background` pattern: a bordered container with rounded corners, `#008577` stroke, optional floating label positioned at top-left with white background.

#### NativeFormWidgets
- `NativeSpinner`: Bordered dropdown matching `bg_spinner`
- `NativeTextField`: Outlined text field matching `edittext_background` with `#008577` stroke, `#9e9e9e` hint
- `NativeAutocomplete`: Green background (`bg_edittext`) with white text, 130dp × 28dp
- `NativeSwitch`: Material SwitchMaterial equivalent
- `NativeButton`: Standard button with 200dp × 50dp default sizing

#### NativeMenuCard
A card with 8dp corner radius, 8dp elevation, 16dp margin, containing a 75dp × 70dp icon and 16sp bold label. Accepts a background tint color.

### 5. Asset Structure

```
assets/
├── images/
│   ├── ic_absensi.png
│   ├── ic_salesorder.png
│   ├── ic_tagihan.png
│   ├── ic_kompetitor.png
│   ├── ic_sampel.png
│   ├── ic_samplev3.png
│   ├── ic_pkb.png
│   ├── ic_loyalty.png
│   ├── ic_muat.png
│   ├── ic_waktu_keliling.png
│   ├── ic_calc.png
│   ├── ic_laporan.png
│   ├── ic_setting.png
│   ├── ic_scan.png
│   ├── target.png
│   ├── nota.png
│   ├── sync2.png
│   ├── phone_call.png
│   ├── phone_chat.png
│   ├── phone_contact.png
│   ├── ribbon.png
│   ├── logo.jpg
│   └── ic_lock.png
├── fonts/
│   ├── Adamina-Regular.ttf
│   ├── Roboto-Regular.ttf
│   ├── Roboto-Bold.ttf
│   ├── Roboto-Light.ttf
│   ├── NunitoSans-Regular.ttf
│   ├── NunitoSans-SemiBold.ttf
│   └── NunitoSans-Bold.ttf
```

### 6. Screen Rewrite Summary

Each screen follows the same transformation pattern:
1. Remove glassmorphic/gradient styling
2. Apply `NativeToolbar` or native-styled AppBar
3. Replace Material 3 cards with native-tinted cards
4. Replace form widgets with `NativeFormWidgets`
5. Apply fixed dp dimensions from native XML

| Screen | Native Layout Reference | Key Changes |
|--------|------------------------|-------------|
| Login | activity_login.xml | Tiled logo background, dark title card, outlined form fields, version ribbon |
| Dashboard | activity_menu.xml | Gray background, 2-column grid, tinted cards with PNG icons |
| Sales Order Entry | activity_sales_order.xml | NativeEntryScaffold, horizontal scroll table, BS columns |
| Settings | activity_setting.xml | Bordered sections, switch grid, phone config section |
| Sync | activity_transfer.xml | Bordered button groups, floating labels |
| Attendance | activity_absensi.xml | Pull-to-refresh, vehicle spinner, photo area |
| Sample Entry | activity_sampel.xml | Extended table columns, sync/lock buttons |
| Payment | popup/styled layout | Nunito Sans typography, rounded buttons |
| All Rekap Screens | Various rekap layouts | Table headers with bg_judul, single-choice lists |

## Data Models

No new data models are required. This feature modifies only the presentation layer. The existing models (from `lib/data/models/`) remain unchanged.

The only data-adjacent additions are:
- **Menu item configuration**: A list of `NativeMenuItem` objects defining icon asset path, label, background tint color, and navigation route for the dashboard grid.
- **Column definition model**: A simple class for table column specs (title, width in dp) used by `NativeTableHeader`.

```dart
class NativeMenuItem {
  final String label;
  final String iconAsset;
  final Color tintColor;
  final String route;
}

class TableColumnDef {
  final String title;
  final double width;  // in logical pixels (matching dp)
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

**PBT Applicability Assessment: NOT APPLICABLE**

This feature consists entirely of UI rendering and static layout styling. All 19 requirements define declarative visual constraints (specific hex colors, fixed dp dimensions, font families, widget hierarchies, asset references). There is no algorithmic logic, data transformation, or input-varying behavior where universal quantification ("for all inputs X, property P(X) holds") would provide value beyond what direct widget-test assertions offer.

Per the decision guide:
- Does behavior vary meaningfully with input? **No** — colors, fonts, and dimensions are constants.
- Are we testing our code's logic? **No** — we are verifying static styling declarations.
- Would 100 iterations find more bugs than 2-3? **No** — a single assertion that toolbar color == #228B22 is sufficient.

**Testing approach used instead:** Widget tests (assert specific ThemeData/widget properties), golden/snapshot tests (visual regression), and manual visual comparison with native screenshots. See Testing Strategy section.

## Error Handling

This feature involves purely presentational changes with minimal error surface:

1. **Missing assets**: If a PNG icon is not found at runtime, Flutter shows a broken-image placeholder. The implementation must ensure all declared assets exist in `pubspec.yaml` and in the `assets/` directory. A build-time check (`flutter pub get` + `flutter build`) validates asset references.

2. **Font loading failure**: If a font file is missing or corrupt, Flutter falls back to the platform default. The fonts must be correctly declared in `pubspec.yaml` with matching file paths.

3. **Layout overflow**: Fixed dp dimensions from native XML may cause overflow on small screens. The implementation must wrap horizontally-scrollable tables in `SingleChildScrollView(scrollDirection: Axis.horizontal)` and use `Flexible`/`Expanded` where the native uses `match_parent`.

4. **Null image assets**: Menu card icons loaded via `Image.asset()` should use an `errorBuilder` to show a placeholder icon if the asset fails to load.

## Testing Strategy

### Why Property-Based Testing Does NOT Apply

This feature is purely UI rendering and layout matching. The requirements define static styling constraints (specific hex colors, font sizes, dp dimensions, widget hierarchies) — there is no input-varying logic, no data transformation, no algorithmic behavior where universal properties would add value over direct assertions. Testing "for all inputs, the toolbar is green" does not exercise meaningful input variation.

### Recommended Testing Approach

**1. Widget Tests (Primary)**
- Verify that theme colors match expected hex values by inspecting `ThemeData` properties
- Verify that shared widgets render with correct dimensions, colors, and text styles
- Verify toolbar height, background color, text style
- Verify menu cards render with correct tint colors and icon assets
- Verify form widgets use correct border colors, hint text styles

**2. Golden Tests (Visual Regression)**
- Capture golden screenshots of key screens (login, dashboard, entry screen) against reference images
- Run `flutter test --update-goldens` to establish baselines
- Detect unintended visual regressions in CI

**3. Integration Tests**
- Navigation flow: verify settings → login → dashboard → entry screen transitions
- Verify splash screen displays before login

**4. Manual Visual Comparison**
- Side-by-side comparison with native app screenshots on same device
- Verify pixel-level accuracy for spacing, colors, and typography that automated tests cannot fully capture

### Test Organization

```
test/
├── app/
│   ├── theme_test.dart          # Verify color/font theme properties
│   └── native_colors_test.dart  # Verify hex constants
├── presentation/
│   ├── shared/
│   │   ├── native_toolbar_test.dart
│   │   ├── native_bordered_section_test.dart
│   │   ├── native_table_header_test.dart
│   │   └── native_form_widgets_test.dart
│   ├── login/
│   │   └── login_view_golden_test.dart
│   ├── dashboard/
│   │   └── dashboard_view_golden_test.dart
│   └── sales_order/
│       └── sales_order_entry_golden_test.dart
```

### Key Test Cases

| Test | What It Verifies | Type |
|------|-----------------|------|
| Theme primary is #008577 | Req 1.1 | Widget test |
| Toolbar height is 35dp, bg #228B22 | Req 7.1 | Widget test |
| Menu grid has 2 columns with correct tints | Req 6.4, 6.6 | Widget test |
| Login card has tiled background | Req 5.1 | Golden test |
| Entry screen table headers are green/white | Req 7.5 | Widget test |
| Bordered section has floating label | Req 19.2 | Widget test |
| Font sizes match spec for each text role | Req 2.4–2.8 | Widget test |
| Navigation: login → dashboard on success | Req 14.3 | Integration test |

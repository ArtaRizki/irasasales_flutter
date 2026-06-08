import 'package:flutter/material.dart';

import 'native_colors.dart';

/// Static TextStyle factory methods matching the native Android app's `styles.xml` typography.
///
/// Uses local font families declared in pubspec.yaml:
/// - Adamina: app title text
/// - Roboto: general UI text (Regular, Bold, Light weights)
/// - NunitoSans: payment popup and styled label text (Regular, SemiBold, Bold weights)
class NativeFonts {
  NativeFonts._();

  /// App title text: Adamina 34sp white.
  /// Used on login and menu screens for the application name.
  static TextStyle appTitle() => const TextStyle(
        fontFamily: 'Adamina',
        fontSize: 34,
        color: Colors.white,
      );

  /// Toolbar title text: Roboto Bold 25sp white.
  /// Used in the 35dp green toolbar header across all screens.
  static TextStyle toolbarTitle() => const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.bold,
        fontSize: 25,
        color: Colors.white,
      );

  /// Subtitle text: Roboto Bold 25sp forest green (#228B22).
  /// Used for the subtitle section below the toolbar on entry screens.
  static TextStyle subtitle() => const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.bold,
        fontSize: 25,
        color: NativeColors.headerGreen,
      );

  /// Standard label text: Roboto Regular 16sp.
  /// Used for form field labels, table headers, and general label text.
  static TextStyle label() => const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.normal,
        fontSize: 16,
      );

  /// Summary footer text: Roboto Regular 13sp.
  /// Used for Jml Item, Subtotal, Total lines in entry screen footers.
  static TextStyle summaryText() => const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.normal,
        fontSize: 13,
      );

  /// Spinner/autocomplete item text: Roboto Light 14sp.
  /// Used for dropdown spinner items matching CustomSpinnerTextStyle.
  static TextStyle spinnerItem() => const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.w300,
        fontSize: 14,
      );

  /// Payment label text: Nunito Sans Regular 13sp #5F6368.
  /// Used for labels in the payment popup (PembayaranLabel style).
  static TextStyle paymentLabel() => const TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.normal,
        fontSize: 13,
        color: NativeColors.textSecondary,
      );

  /// Payment value text: Nunito Sans SemiBold 14sp #202124.
  /// Used for values in the payment popup (PembayaranValue style).
  static TextStyle paymentValue() => const TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: NativeColors.textBody,
      );

  /// Payment bold value text: Nunito Sans Bold 15sp #202124.
  /// Used for bold values in the payment popup (PembayaranValueBold style).
  static TextStyle paymentValueBold() => const TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: NativeColors.textBody,
      );

  /// Payment title text: Nunito Sans Bold 16sp #202124.
  /// Used for section titles in the payment popup (PembayaranTitle style).
  static TextStyle paymentTitle() => const TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: NativeColors.textBody,
      );

  /// Payment section label text: Nunito Sans Bold 12sp uppercase #008577, 0.05 letter spacing.
  /// Used for section labels in the payment popup (PembayaranSectionLabel style).
  static TextStyle paymentSection() => TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: NativeColors.primary,
        letterSpacing: 0.05 * 12, // 0.05em relative to font size
        // Apply uppercase via Text widget's textTransform or manually uppercasing the string
      );

  /// Payment total value text: Nunito Sans Bold 18sp #008577.
  /// Used for the total value in the payment popup (PembayaranTotalValue style).
  static TextStyle paymentTotal() => const TextStyle(
        fontFamily: 'NunitoSans',
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: NativeColors.primary,
      );
}

import 'package:flutter/material.dart';

import '../../app/native_fonts.dart';
import 'native_toolbar.dart';

/// A scaffold widget that encodes the common entry screen structural pattern
/// from the native Android app.
///
/// Composes the fixed vertical layout:
/// NativeToolbar → subtitle section → heading section → phone section →
/// data table slot → summary footer → button bar slot.
///
/// Each section is a slot that is only rendered if its corresponding parameter
/// is non-null, allowing screens to selectively include sections.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7
class NativeEntryScaffold extends StatelessWidget {
  /// Title text displayed in the NativeToolbar (35dp, #228B22 bg, white 25sp).
  final String title;

  /// Optional subtitle text displayed below the toolbar in green (#228B22) at 25sp.
  final String? subtitle;

  /// Optional slot for the heading section (scan button, area autocomplete,
  /// customer spinner, nota/date labels).
  final Widget? headingWidget;

  /// Optional slot for the phone number rows section (two rows with phone icons).
  final Widget? phoneSection;

  /// Optional slot for the data table (NativeTableHeader + scrollable list).
  final Widget? tableWidget;

  /// Optional slot for the summary footer (Jml Item, Subtotal, Total, etc.).
  final Widget? summaryWidget;

  /// Optional slot for the bottom button bar (Tambah, Simpan, Hapus, etc.).
  final Widget? buttonBar;

  /// Whether to wrap the content (below toolbar) in a SingleChildScrollView.
  final bool scrollable;

  const NativeEntryScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.headingWidget,
    this.phoneSection,
    this.tableWidget,
    this.summaryWidget,
    this.buttonBar,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toolbar header: 35dp, forest green background, white centered title
        NativeToolbar(title: title),

        // Remaining content either scrollable or fixed
        Expanded(
          child: scrollable
              ? SingleChildScrollView(
                  child: _buildContent(),
                )
              : _buildContent(),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subtitle section: green text at 25sp below toolbar
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              subtitle!,
              style: NativeFonts.subtitle(),
            ),
          ),

        // Heading section slot: scan button, autocomplete, customer spinner, etc.
        if (headingWidget != null) headingWidget!,

        // Phone section slot: two phone number rows with icons
        if (phoneSection != null) phoneSection!,

        // Data table slot: table header + list
        if (tableWidget != null) tableWidget!,

        // Summary footer slot: item counts and totals
        if (summaryWidget != null) summaryWidget!,

        // Button bar slot: action buttons at the bottom
        if (buttonBar != null) buttonBar!,
      ],
    );
  }
}

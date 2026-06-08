import 'package:flutter/material.dart';

import '../../app/native_colors.dart';

/// Defines a column in a native-style table header.
class TableColumnDef {
  /// Column header title text.
  final String title;

  /// Fixed width in logical pixels (matching native dp).
  final double width;

  const TableColumnDef({required this.title, required this.width});
}

/// A row of green header cells matching the native Android table header style.
///
/// Each cell has a #228B22 (forest green) background with centered white 16sp
/// text. Cells are separated by a 1dp right margin. A -1dp top offset is applied
/// via [Transform.translate] to create a seamless border with the list below.
class NativeTableHeader extends StatelessWidget {
  /// Column definitions specifying title and width for each header cell.
  final List<TableColumnDef> columns;

  const NativeTableHeader({super.key, required this.columns});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -1), // -1dp top margin for seamless border
      child: Row(
        children: columns.asMap().entries.map((entry) {
          final isLast = entry.key == columns.length - 1;
          final col = entry.value;
          return Container(
            width: col.width,
            height: 30, // standard header height
            margin: EdgeInsets.only(right: isLast ? 0 : 1),
            color: NativeColors.headerGreen,
            alignment: Alignment.center,
            child: Text(
              col.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
            ),
          );
        }).toList(),
      ),
    );
  }
}

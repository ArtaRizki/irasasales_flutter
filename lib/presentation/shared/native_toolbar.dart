import 'package:flutter/material.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';

/// A 35dp height toolbar with forest green (#228B22) background and centered
/// white 25sp title text, replicating the native Android app's toolbar header.
///
/// This widget replaces the Material AppBar for screens that need the exact
/// native toolbar appearance.
class NativeToolbar extends StatelessWidget {
  final String title;

  const NativeToolbar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35,
      color: NativeColors.headerGreen,
      alignment: Alignment.center,
      child: Text(
        title,
        style: NativeFonts.toolbarTitle(),
      ),
    );
  }
}

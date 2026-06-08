import 'package:flutter/material.dart';

import '../../app/native_colors.dart';

/// A bordered container with rounded corners and colorPrimary (#008577) stroke,
/// replicating the native Android app's `edittext_background` drawable pattern.
///
/// Supports an optional floating label positioned at top-left with a white
/// background behind the text to visually "cut" the border, matching the native
/// "outline label on border" pattern used in Login, Sync, and Settings screens.
///
/// Applies 10dp vertical margin between sections as per the native layout.
class NativeBorderedSection extends StatelessWidget {
  /// Optional floating label text displayed at top-left of the border.
  final String? label;

  /// The child widget rendered inside the bordered container.
  final Widget child;

  /// Padding inside the bordered container. Defaults to 12dp all sides.
  final EdgeInsetsGeometry padding;

  const NativeBorderedSection({
    super.key,
    this.label,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              border: Border.all(
                color: NativeColors.primary,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: child,
          ),
          if (label != null)
            Positioned(
              left: 12,
              top: -8,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: NativeColors.primary,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

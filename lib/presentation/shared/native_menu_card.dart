import 'package:flutter/material.dart';

/// A card widget replicating the native Android app's dashboard menu card.
///
/// Each card has 8dp corner radius, 8dp elevation, and 16dp margin on all sides.
/// The inner content area is 120dp x 93dp containing a 75dp x 70dp icon image
/// and a 16sp bold label centered below the icon.
///
/// Accepts a [tintColor] for the card background, [iconAsset] path for the PNG icon,
/// [label] text, and an [onTap] callback for navigation.
///
/// Includes an errorBuilder fallback for missing or broken assets.
class NativeMenuCard extends StatelessWidget {
  /// Background tint color for the card.
  final Color tintColor;

  /// Asset path for the menu icon (e.g. 'assets/images/ic_salesorder.png').
  final String iconAsset;

  /// Text label displayed below the icon.
  final String label;

  /// Callback invoked when the card is tapped.
  final VoidCallback? onTap;

  const NativeMenuCard({
    super.key,
    required this.tintColor,
    required this.iconAsset,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      color: tintColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 120,
          height: 93,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconAsset,
                width: 75,
                height: 70,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: Colors.grey.shade600,
                  );
                },
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/native_fonts.dart';
import 'splash_controller.dart';

/// Splash screen matching the native Android app's startup appearance.
///
/// Displays the native logo.jpg as a centered tiled background pattern
/// (matching loginbackground.xml bitmap configuration) with the app name
/// in Adamina 34sp inside a dark CardView with 8dp corner radius.
///
/// Validates: Requirements 4.1, 4.2
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Reference the controller to ensure it's instantiated
    // (triggers onInit which handles navigation)
    controller;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/logo.jpg'),
            repeat: ImageRepeat.repeat,
            alignment: Alignment.center,
          ),
        ),
        child: Center(
          child: Card(
            color: Colors.black87,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                'IRASA SALES',
                style: NativeFonts.appTitle(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';

/// A bordered dropdown/spinner widget matching the native `bg_spinner` drawable.
///
/// Renders a [DropdownButtonFormField] inside a bordered container with an arrow
/// indicator, using 14sp Roboto Light text for items (matching CustomSpinnerTextStyle).
///
/// Requirement 15.1: bg_spinner bordered dropdown with arrow indicator.
/// Requirement 15.6: 14sp Roboto Light for spinner item text.
class NativeSpinner<T> extends StatelessWidget {
  /// The list of dropdown items.
  final List<DropdownMenuItem<T>> items;

  /// The currently selected value.
  final T? value;

  /// Callback when selection changes.
  final ValueChanged<T?>? onChanged;

  /// Hint text displayed when no value is selected.
  final String? hint;

  /// Optional fixed width for the spinner.
  final double? width;

  const NativeSpinner({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.hint,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final dropdown = DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      hint: hint != null
          ? Text(hint!, style: NativeFonts.spinnerItem())
          : null,
      style: NativeFonts.spinnerItem().copyWith(color: NativeColors.textDark),
      icon: const Icon(Icons.arrow_drop_down, color: NativeColors.primary),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary, width: 2),
        ),
        isDense: true,
      ),
      isExpanded: true,
    );

    if (width != null) {
      return SizedBox(width: width, child: dropdown);
    }
    return dropdown;
  }
}

/// An outlined text field matching the native `edittext_background` drawable.
///
/// Uses [OutlineInputBorder] with colorPrimary (#008577) stroke and hintGray
/// (#9E9E9E) hint text, replicating the CustomTilStyle OutlinedBox.Dense pattern.
///
/// Requirement 15.2: outlined border with colorPrimary stroke, hintGray hint,
/// OutlinedBox.Dense style.
class NativeTextField extends StatelessWidget {
  /// Text editing controller.
  final TextEditingController? controller;

  /// Hint text displayed when the field is empty.
  final String? hint;

  /// Optional floating label text.
  final String? label;

  /// Maximum character length.
  final int? maxLength;

  /// Keyboard type for the input.
  final TextInputType? keyboardType;

  /// Whether to obscure text (for passwords).
  final bool obscureText;

  /// Optional fixed width for the field.
  final double? width;

  /// Optional callback when text changes.
  final ValueChanged<String>? onChanged;

  const NativeTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.maxLength,
    this.keyboardType,
    this.obscureText = false,
    this.width,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textField = TextFormField(
      controller: controller,
      maxLength: maxLength,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        hintStyle: const TextStyle(
          color: NativeColors.hintGray,
          fontFamily: 'Roboto',
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: NativeColors.primary, width: 2),
        ),
        isDense: true,
        counterText: '', // Hide the character counter
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: textField);
    }
    return textField;
  }
}

/// A green background autocomplete field matching the native `bg_edittext` drawable.
///
/// Renders a container with headerGreen (#228B22) background and white text at
/// 14sp, with fixed dimensions of 130dp width and 28dp height.
///
/// Requirement 15.3: bg_edittext appearance with colored background, white text,
/// 130dp x 28dp.
class NativeAutocomplete extends StatelessWidget {
  /// Text editing controller.
  final TextEditingController? controller;

  /// Callback when text changes.
  final ValueChanged<String>? onChanged;

  /// Hint text displayed when the field is empty.
  final String? hint;

  const NativeAutocomplete({
    super.key,
    this.controller,
    this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 28,
      decoration: BoxDecoration(
        color: NativeColors.headerGreen,
        borderRadius: BorderRadius.circular(4),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w300,
          fontSize: 14,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w300,
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.7),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}

/// A Material Switch widget wrapper matching the native SwitchMaterial.
///
/// Uses colorPrimary (#008577) as the active color.
///
/// Requirement 15.4: Material SwitchMaterial equivalent for toggle switches.
class NativeSwitch extends StatelessWidget {
  /// Whether the switch is on.
  final bool value;

  /// Callback when the switch is toggled.
  final ValueChanged<bool>? onChanged;

  /// Optional label text displayed next to the switch.
  final String? label;

  const NativeSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final switchWidget = Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: NativeColors.primary,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return null;
      }),
    );

    if (label != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label!,
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          switchWidget,
        ],
      );
    }
    return switchWidget;
  }
}

/// A standard button matching native Button appearance with default 200dp x 50dp sizing.
///
/// Requirement 15.5: standard button with default 200dp width, 50dp height for
/// primary actions.
class NativeButton extends StatelessWidget {
  /// The button label text.
  final String text;

  /// Callback when the button is pressed.
  final VoidCallback? onPressed;

  /// Optional custom width. Defaults to 200dp.
  final double? width;

  /// Optional custom height. Defaults to 50dp.
  final double? height;

  const NativeButton({
    super.key,
    required this.text,
    this.onPressed,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 200,
      height: height ?? 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: Size(width ?? 200, height ?? 50),
        ),
        child: Text(text),
      ),
    );
  }
}

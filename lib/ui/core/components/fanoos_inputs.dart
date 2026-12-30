import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_typography.dart';

/// Standard rounded text input field for Fanoos (supports child & parent modes).
class FanoosTextField extends StatelessWidget {
  const FanoosTextField({
    super.key,
    this.controller,
    required this.isArabic,
    this.label,
    this.hintText,
    this.errorText,
    this.prefixIcon,
    this.suffixWidget,
    this.keyboardType,
    this.obscureText = false,
    this.isChildMode = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final bool isArabic;
  final String? label;
  final String? hintText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixWidget;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool isChildMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final radius = isChildMode
        ? FanoosRadii.inputBorderRadius
        : FanoosRadii.parentInputBorderRadius;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: isChildMode
                ? FanoosTypography.childBody(
                    isArabic: isArabic,
                    size: 20,
                    weight: FontWeight.w800,
                  )
                : FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 14,
                    weight: FontWeight.w700,
                  ),
          ),
          const SizedBox(height: 6),
        ],
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: isChildMode
                ? FanoosSizes.childMinTouch
                : FanoosSizes.parentMinTouch,
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: isChildMode
                ? FanoosTypography.childBody(isArabic: isArabic, size: 20)
                : FanoosTypography.parentBody(isArabic: isArabic, size: 15),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: FanoosTypography.parentBody(
                isArabic: isArabic,
                size: isChildMode ? 16 : 14,
                color: FanoosColors.mutedText,
              ),
              filled: true,
              fillColor: FanoosColors.surface,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isChildMode ? 16 : 12,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: FanoosColors.mutedText)
                  : null,
              suffixIcon: suffixWidget,
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: hasError ? FanoosColors.softError : FanoosColors.border,
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: hasError ? FanoosColors.softError : FanoosColors.primary,
                  width: 2.2,
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: FanoosTypography.caption(
              isArabic: isArabic,
              size: 13,
              color: FanoosColors.softErrorDark,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

/// Password input field with show/hide eye toggle.
class FanoosPasswordField extends StatefulWidget {
  const FanoosPasswordField({
    super.key,
    this.controller,
    required this.isArabic,
    this.label,
    this.hintText,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController? controller;
  final bool isArabic;
  final String? label;
  final String? hintText;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  State<FanoosPasswordField> createState() => _FanoosPasswordFieldState();
}

class _FanoosPasswordFieldState extends State<FanoosPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return FanoosTextField(
      controller: widget.controller,
      isArabic: widget.isArabic,
      label: widget.label,
      hintText: widget.hintText ?? '••••••••',
      errorText: widget.errorText,
      obscureText: _obscure,
      prefixIcon: Icons.lock_outline_rounded,
      onChanged: widget.onChanged,
      suffixWidget: IconButton(
        tooltip: widget.isArabic
            ? (_obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور')
            : (_obscure ? 'Show password' : 'Hide password'),
        onPressed: () => setState(() => _obscure = !_obscure),
        constraints: const BoxConstraints(
          minWidth: FanoosSizes.parentMinTouch,
          minHeight: FanoosSizes.parentMinTouch,
        ),
        icon: Icon(
          _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          color: FanoosColors.mutedText,
        ),
      ),
    );
  }
}

/// 4-digit (or N-digit) OTP verification boxes forced LTR for numeric digits.
class FanoosOtpField extends StatefulWidget {
  const FanoosOtpField({
    super.key,
    this.length = 4,
    this.onCompleted,
    this.onChanged,
  });

  final int length;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;

  @override
  State<FanoosOtpField> createState() => _FanoosOtpFieldState();
}

class _FanoosOtpFieldState extends State<FanoosOtpField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentValue => _controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.length, (index) {
          return Container(
            width: 58,
            height: 62,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: FanoosTypography.numeric(
                fontSize: 24,
                color: FanoosColors.primary,
              ),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: FanoosColors.surface,
                enabledBorder: OutlineInputBorder(
                  borderRadius: FanoosRadii.parentInputBorderRadius,
                  borderSide: const BorderSide(
                    color: FanoosColors.border,
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: FanoosRadii.parentInputBorderRadius,
                  borderSide: const BorderSide(
                    color: FanoosColors.primary,
                    width: 2.5,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value.isNotEmpty && index + 1 < widget.length) {
                  _focusNodes[index + 1].requestFocus();
                } else if (value.isEmpty && index > 0) {
                  _focusNodes[index - 1].requestFocus();
                }
                final code = _currentValue;
                widget.onChanged?.call(code);
                if (code.length == widget.length) {
                  widget.onCompleted?.call(code);
                }
              },
            ),
          );
        }),
      ),
    );
  }
}

/// Smooth pill toggle switch meeting parent 44px touch target guidelines.
class FanoosToggle extends StatelessWidget {
  const FanoosToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = FanoosColors.primary,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: FanoosSizes.parentMinTouch,
          minHeight: FanoosSizes.parentMinTouch,
        ),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 56,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? activeColor : FanoosColors.disabledBg,
              borderRadius: FanoosRadii.chipBorderRadius,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded custom slider with optional value badge (e.g. Screen Time limit).
class FanoosSlider extends StatelessWidget {
  const FanoosSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.activeColor = FanoosColors.primary,
    this.valueLabel,
    required this.isArabic,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int? divisions;
  final Color activeColor;
  final String? valueLabel;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (valueLabel != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: FanoosColors.lighterTint(activeColor),
                borderRadius: FanoosRadii.chipBorderRadius,
              ),
              child: Text(
                valueLabel!,
                style: FanoosTypography.numeric(
                  fontSize: 14,
                  color: FanoosColors.darkerTint(activeColor),
                ),
              ),
            ),
          ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: activeColor,
            inactiveTrackColor: FanoosColors.surfaceAlt,
            thumbColor: activeColor,
            overlayColor: activeColor.withValues(alpha: 0.16),
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// Pill segmented tabs.
class FanoosTabs extends StatelessWidget {
  const FanoosTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    required this.isArabic,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: FanoosColors.surfaceAlt,
        borderRadius: FanoosRadii.chipBorderRadius,
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: FanoosSizes.parentMinTouch,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? FanoosColors.primary : Colors.transparent,
                    borderRadius: FanoosRadii.chipBorderRadius,
                  ),
                  child: Text(
                    tabs[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FanoosTypography.parentBody(
                      isArabic: isArabic,
                      size: 14,
                      weight: FontWeight.w800,
                      color: isSelected ? Colors.white : FanoosColors.mutedText,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Fully rounded selectable / tag chip.
class FanoosChip extends StatelessWidget {
  const FanoosChip({
    super.key,
    required this.label,
    required this.isArabic,
    this.selected = false,
    this.onTap,
    this.icon,
    this.color = FanoosColors.primary,
    this.isChildMode = false,
  });

  final String label;
  final bool isArabic;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool isChildMode;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? color : FanoosColors.surface;
    final fg = selected ? Colors.white : FanoosColors.text;
    final minHeight = isChildMode
        ? FanoosSizes.childMinTouch
        : FanoosSizes.parentMinTouch;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: FanoosRadii.chipBorderRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          constraints: BoxConstraints(
            minHeight: onTap != null ? minHeight : 34,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isChildMode ? 18 : 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: FanoosRadii.chipBorderRadius,
            border: Border.all(
              color: selected ? color : FanoosColors.border,
              width: 1.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: isChildMode ? 20 : 17, color: fg),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isChildMode
                      ? FanoosTypography.childBody(
                          isArabic: isArabic,
                          size: 20,
                          weight: FontWeight.w700,
                          color: fg,
                        )
                      : FanoosTypography.parentBody(
                          isArabic: isArabic,
                          size: 14,
                          weight: FontWeight.w700,
                          color: fg,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


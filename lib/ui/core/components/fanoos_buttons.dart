import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';

enum FanoosButtonVariant {
  primary,
  secondary,
  ghost,
  disabled,
}

/// Fanoos button supporting both Child (chunky 3D, 64px tall, 20px radius,
/// sinks 4px on press) and Parent (compact, 44-48px, 12px radius) modes,
/// with automatic WCAG text contrast and visible keyboard focus ring.
class FanoosButton extends StatefulWidget {
  const FanoosButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FanoosButtonVariant.primary,
    this.isChildMode = true,
    this.isArabic = true,
    this.icon,
    this.fullWidth = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final FanoosButtonVariant variant;
  final bool isChildMode;
  final bool isArabic;
  final IconData? icon;
  final bool fullWidth;
  final Color? color;

  @override
  State<FanoosButton> createState() => _FanoosButtonState();
}

class _FanoosButtonState extends State<FanoosButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _isDisabled =>
      widget.variant == FanoosButtonVariant.disabled || widget.onPressed == null;

  @override
  Widget build(BuildContext context) {
    final radius = widget.isChildMode
        ? FanoosRadii.childButtonBorderRadius
        : FanoosRadii.parentButtonBorderRadius;
    final height = widget.isChildMode
        ? FanoosSizes.childPrimaryButtonHeight
        : FanoosSizes.parentPrimaryButtonHeight;

    final baseColor = widget.color ??
        switch (widget.variant) {
          FanoosButtonVariant.primary => FanoosColors.primary,
          FanoosButtonVariant.secondary => FanoosColors.secondary,
          FanoosButtonVariant.ghost => Colors.transparent,
          FanoosButtonVariant.disabled => FanoosColors.disabledBg,
        };

    final darkerColor = switch (widget.variant) {
      FanoosButtonVariant.primary => FanoosColors.darkerTint(baseColor),
      FanoosButtonVariant.secondary => FanoosColors.darkerTint(baseColor),
      FanoosButtonVariant.ghost => Colors.transparent,
      FanoosButtonVariant.disabled => FanoosColors.disabledDark,
    };

    final bool highLuminanceBg =
        baseColor != Colors.transparent && baseColor.computeLuminance() > 0.42;

    final textColor = switch (widget.variant) {
      FanoosButtonVariant.primary =>
        highLuminanceBg ? FanoosColors.text : Colors.white,
      FanoosButtonVariant.secondary =>
        highLuminanceBg ? FanoosColors.text : Colors.white,
      FanoosButtonVariant.ghost => widget.color ?? FanoosColors.primary,
      FanoosButtonVariant.disabled => FanoosColors.mutedText,
    };

    final labelStyle = widget.isChildMode
        ? FanoosTypography.childButton(
            isArabic: widget.isArabic,
            color: textColor,
          )
        : FanoosTypography.parentBody(
            isArabic: widget.isArabic,
            color: textColor,
            size: 15,
            weight: FontWeight.w800,
          );

    final isChunky3D = widget.isChildMode &&
        widget.variant != FanoosButtonVariant.ghost;

    final sinkOffset = isChunky3D && _pressed && !_isDisabled
        ? FanoosSizes.chunkyPressSink
        : 0.0;

    final content = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(
            widget.icon,
            color: textColor,
            size: widget.isChildMode ? 24 : 20,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
        ),
      ],
    );

    return FocusableActionDetector(
      enabled: !_isDisabled,
      onShowFocusHighlight: (f) => setState(() => _focused = f),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            if (!_isDisabled) widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTapDown: _isDisabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _isDisabled
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              },
        onTapCancel:
            _isDisabled ? null : () => setState(() => _pressed = false),
        child: Semantics(
          button: true,
          enabled: !_isDisabled,
          label: widget.label,
          child: Padding(
            padding: EdgeInsets.only(bottom: isChunky3D ? 8 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, sinkOffset, 0),
              constraints: BoxConstraints(
                minHeight: widget.isChildMode
                    ? FanoosSizes.childMinTouch
                    : FanoosSizes.parentMinTouch,
                minWidth: widget.isChildMode
                    ? FanoosSizes.childMinTouch
                    : FanoosSizes.parentMinTouch,
              ),
              height: height,
              width: widget.fullWidth ? double.infinity : null,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isChildMode ? 24 : 18,
              ),
              decoration: BoxDecoration(
                color: widget.variant == FanoosButtonVariant.ghost
                    ? (_pressed
                        ? (widget.color ?? FanoosColors.primary)
                            .withValues(alpha: 0.1)
                        : FanoosColors.surfaceAlt.withValues(alpha: 0.65))
                    : baseColor,
                borderRadius: radius,
                border: _focused
                    ? Border.all(color: FanoosColors.accent, width: 3)
                    : (widget.variant == FanoosButtonVariant.ghost
                        ? Border.all(
                            color: (widget.color ?? FanoosColors.primary)
                                .withValues(alpha: 0.25),
                            width: 2,
                          )
                        : null),
                boxShadow: isChunky3D
                    ? FanoosShadows.chunky3D(
                        darkerColor,
                        pressed: _pressed && !_isDisabled,
                      )
                    : null,
              ),
              alignment: Alignment.center,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile circular/rounded icon button honoring 56px (child) / 44px (parent) touch targets,
/// visible keyboard focus ring, and semantic accessibility label.
class FanoosIconButton extends StatefulWidget {
  const FanoosIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isChildMode = true,
    this.backgroundColor,
    this.iconColor,
    this.badgeText,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isChildMode;
  final Color? backgroundColor;
  final Color? iconColor;
  final String? badgeText;

  @override
  State<FanoosIconButton> createState() => _FanoosIconButtonState();
}

class _FanoosIconButtonState extends State<FanoosIconButton> {
  bool _pressed = false;
  bool _focused = false;

  String get _semanticLabel {
    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      return widget.tooltip!;
    }
    if (widget.icon == Icons.arrow_back_rounded) return 'رجوع';
    if (widget.icon == Icons.close_rounded) return 'إغلاق';
    if (widget.icon == Icons.volume_up_rounded) return 'تشغيل الصوت';
    if (widget.icon == Icons.play_arrow_rounded) return 'تشغيل';
    return 'زر';
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.isChildMode
        ? FanoosSizes.childMinTouch
        : FanoosSizes.parentMinTouch;
    final bg = widget.backgroundColor ?? FanoosColors.surface;
    final fg = widget.iconColor ?? FanoosColors.text;
    final shadowColor = widget.backgroundColor != null
        ? FanoosColors.darkerTint(bg)
        : FanoosColors.border;

    final button = FocusableActionDetector(
      enabled: widget.onPressed != null,
      onShowFocusHighlight: (f) => setState(() => _focused = f),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        enabled: widget.onPressed != null,
        label: _semanticLabel,
        child: GestureDetector(
          onTapDown: widget.onPressed == null
              ? null
              : (_) => setState(() => _pressed = true),
          onTapUp: widget.onPressed == null
              ? null
              : (_) {
                  setState(() => _pressed = false);
                  widget.onPressed?.call();
                },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(widget.isChildMode ? 20 : 12),
              border: _focused
                  ? Border.all(color: FanoosColors.accent, width: 2.5)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  offset: Offset(0, _pressed ? 2 : 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: fg,
                  size: widget.isChildMode ? 26 : 22,
                ),
                if (widget.badgeText != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: FanoosColors.accent,
                        borderRadius: FanoosRadii.chipBorderRadius,
                      ),
                      child: Text(
                        widget.badgeText!,
                        style: FanoosTypography.numeric(
                          fontSize: 10,
                          color: FanoosColors.text,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Tooltip(message: _semanticLabel, child: button);
  }
}

import 'package:flutter/material.dart';
import '../../../design_system/fanoos_colors.dart';
import '../../../design_system/fanoos_radii.dart';
import '../../../design_system/fanoos_shadows.dart';
import '../../../design_system/fanoos_typography.dart';
import '../illustrations/fenny_mascot.dart';
import 'fanoos_buttons.dart';
import 'fanoos_inputs.dart';

/// Rounded 28px Fanoos modal dialog.
class FanoosModalDialog extends StatelessWidget {
  const FanoosModalDialog({
    super.key,
    required this.title,
    required this.body,
    required this.isArabic,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.pose = FennyPose.happy,
    this.isChildMode = true,
  });

  final String title;
  final String body;
  final bool isArabic;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final FennyPose? pose;
  final bool isChildMode;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: FanoosColors.surface,
          borderRadius: FanoosRadii.cardBorderRadius,
          boxShadow: FanoosShadows.card,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pose != null) ...[
              FennyMascot(pose: pose!, size: 96),
              const SizedBox(height: 12),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: isChildMode
                  ? FanoosTypography.childHeading(isArabic: isArabic, size: 28)
                  : FanoosTypography.parentHeading(isArabic: isArabic, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: isChildMode
                  ? FanoosTypography.childBody(
                      isArabic: isArabic,
                      color: FanoosColors.mutedText,
                    )
                  : FanoosTypography.parentBody(
                      isArabic: isArabic,
                      color: FanoosColors.mutedText,
                    ),
            ),
            const SizedBox(height: 20),
            FanoosButton(
              label: primaryLabel,
              onPressed: onPrimary,
              isChildMode: isChildMode,
              isArabic: isArabic,
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 10),
              FanoosButton(
                label: secondaryLabel!,
                onPressed: onSecondary ?? () => Navigator.of(context).pop(),
                variant: FanoosButtonVariant.ghost,
                isChildMode: isChildMode,
                isArabic: isArabic,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<T?> showFanoosModalDialog<T>(
  BuildContext context, {
  required String title,
  required String body,
  required bool isArabic,
  required String primaryLabel,
  required VoidCallback onPrimary,
  String? secondaryLabel,
  VoidCallback? onSecondary,
  FennyPose? pose = FennyPose.happy,
  bool isChildMode = true,
}) {
  return showDialog<T>(
    context: context,
    builder: (dialogContext) => FanoosModalDialog(
      title: title,
      body: body,
      isArabic: isArabic,
      primaryLabel: primaryLabel,
      onPrimary: () {
        Navigator.of(dialogContext).pop();
        onPrimary();
      },
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary ?? () => Navigator.of(dialogContext).pop(),
      pose: pose,
      isChildMode: isChildMode,
    ),
  );
}

/// Reusable rounded Bottom Sheet container.
class FanoosBottomSheet extends StatelessWidget {
  const FanoosBottomSheet({
    super.key,
    required this.title,
    required this.isArabic,
    required this.child,
  });

  final String title;
  final bool isArabic;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: FanoosColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(FanoosRadii.card),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: FanoosColors.border,
              borderRadius: FanoosRadii.chipBorderRadius,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: FanoosTypography.parentHeading(isArabic: isArabic, size: 20),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

Future<T?> showFanoosBottomSheet<T>(
  BuildContext context, {
  required String title,
  required bool isArabic,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => FanoosBottomSheet(
      title: title,
      isArabic: isArabic,
      child: child,
    ),
  );
}

/// Adult verification Parent-Gate dialog protecting parent routes.
class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({
    super.key,
    required this.isArabic,
    required this.onVerified,
  });

  final bool isArabic;
  final VoidCallback onVerified;

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  static const int _a = 7;
  static const int _b = 4;
  static const int _expected = _a * _b;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == _expected) {
      Navigator.of(context).pop(true);
      widget.onVerified();
      return;
    }
    setState(() {
      _error = widget.isArabic
          ? 'الإجابة مش مظبوطة، جرّب تاني (٧ × ٤ = ٢٨)'
          : 'Not quite right — hint: 7 × 4 = 28';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: FanoosColors.surface,
          borderRadius: FanoosRadii.cardBorderRadius,
          boxShadow: FanoosShadows.card,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: FanoosColors.primaryLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: FanoosColors.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.isArabic ? 'بوابة ولي الأمر' : 'Parent Verification',
              textAlign: TextAlign.center,
              style: FanoosTypography.parentHeading(
                isArabic: widget.isArabic,
                size: 22,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.isArabic
                  ? 'للتأكد إنك ولي الأمر، اكتب ناتج المسألة:'
                  : 'To continue to Parent Dashboard, solve:',
              textAlign: TextAlign.center,
              style: FanoosTypography.parentBody(
                isArabic: widget.isArabic,
                color: FanoosColors.mutedText,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: FanoosColors.surfaceAlt,
                borderRadius: FanoosRadii.parentButtonBorderRadius,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$_a × $_b = ?',
                  style: FanoosTypography.numeric(
                    fontSize: 24,
                    color: FanoosColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FanoosTextField(
              controller: _controller,
              isArabic: widget.isArabic,
              isChildMode: false,
              keyboardType: TextInputType.number,
              hintText: widget.isArabic ? 'اكتب الناتج (28)' : 'Enter answer (28)',
              errorText: _error,
              onSubmitted: (_) => _verify(),
            ),
            const SizedBox(height: 18),
            FanoosButton(
              label: widget.isArabic ? 'دخول لوحة ولي الأمر' : 'Enter Dashboard',
              onPressed: _verify,
              isChildMode: false,
              isArabic: widget.isArabic,
            ),
            const SizedBox(height: 8),
            FanoosButton(
              label: widget.isArabic ? 'إلغاء' : 'Cancel',
              onPressed: () => Navigator.of(context).pop(false),
              variant: FanoosButtonVariant.ghost,
              isChildMode: false,
              isArabic: widget.isArabic,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> showParentGateDialog(
  BuildContext context, {
  required bool isArabic,
  required VoidCallback onVerified,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => ParentGateDialog(
      isArabic: isArabic,
      onVerified: onVerified,
    ),
  );
}


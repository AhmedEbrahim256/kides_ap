import 'package:flutter/material.dart';
import '../../../../design_system/fanoos_colors.dart';
import '../../../../design_system/fanoos_radii.dart';
import '../../../../design_system/fanoos_shadows.dart';
import '../../../../design_system/fanoos_typography.dart';
import '../../../core/components/fanoos_buttons.dart';
import '../../../core/components/fanoos_feedback.dart';
import '../../../core/components/fanoos_overlays.dart';
import '../../../core/illustrations/fanoos_logo.dart';

/// Opens the A4 Worksheet Preview Bottom Sheet with exercises (match, trace, count, circle)
/// and Download PDF / Print / Share actions.
Future<void> showA4WorksheetSheet(
  BuildContext context, {
  required String lessonTitle,
  required bool isArabic,
}) {
  return showFanoosBottomSheet(
    context,
    title: isArabic ? 'معاينة ورقة العمل (A4)' : 'A4 Worksheet Preview',
    isArabic: isArabic,
    child: A4WorksheetPreviewContent(
      lessonTitle: lessonTitle,
      isArabic: isArabic,
    ),
  );
}

class A4WorksheetPreviewContent extends StatelessWidget {
  const A4WorksheetPreviewContent({
    super.key,
    required this.lessonTitle,
    required this.isArabic,
  });

  final String lessonTitle;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Framed A4 Sheet
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: FanoosColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: FanoosColors.border, width: 1.5),
            boxShadow: FanoosShadows.softCard,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const FanoosLogo(size: 24, showWordmark: true),
                  const Spacer(),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: FanoosColors.surfaceAlt,
                        borderRadius: FanoosRadii.chipBorderRadius,
                      ),
                      child: Text(
                        'A4 Printable',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FanoosTypography.numeric(
                          fontSize: 11,
                          color: FanoosColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              Text(
                lessonTitle,
                style: FanoosTypography.parentHeading(
                  isArabic: isArabic,
                  size: 16,
                ),
              ),
              const SizedBox(height: 10),
              _ExerciseRow(
                number: '1',
                title: isArabic
                    ? 'وصّل الرقم بعدد النجوم الصحيح'
                    : 'Match each number to stars',
                preview: '3  ••••  ★ ★ ★',
                isArabic: isArabic,
              ),
              const SizedBox(height: 8),
              _ExerciseRow(
                number: '2',
                title: isArabic
                    ? 'تتبع واكتب على النقط'
                    : 'Trace & write along the dots',
                preview: '١   ٢   ٣   ٤   ٥',
                isArabic: isArabic,
              ),
              const SizedBox(height: 8),
              _ExerciseRow(
                number: '3',
                title: isArabic
                    ? 'عدّ الأشكال واكتب المجموع'
                    : 'Count shapes and write total',
                preview: '● ● ● ●  =  [   ]',
                isArabic: isArabic,
              ),
              const SizedBox(height: 8),
              _ExerciseRow(
                number: '4',
                title: isArabic
                    ? 'حوط الإجابة الصحيحة'
                    : 'Circle the correct answer',
                preview: '2 + 3 =  ( 4  |  5  |  6 )',
                isArabic: isArabic,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'تحميل PDF' : 'PDF',
                icon: Icons.picture_as_pdf_rounded,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () {
                  Navigator.of(context).pop();
                  showFanoosToast(
                    context,
                    message: isArabic
                        ? 'تم حفظ ورقة العمل PDF!'
                        : 'Worksheet PDF saved!',
                    isArabic: isArabic,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'طباعة' : 'Print',
                icon: Icons.print_rounded,
                variant: FanoosButtonVariant.secondary,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () {
                  Navigator.of(context).pop();
                  showFanoosToast(
                    context,
                    message: isArabic
                        ? 'تم إرسال الورقة للطباعة!'
                        : 'Sent to printer!',
                    isArabic: isArabic,
                    type: FanoosToastType.info,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FanoosButton(
                label: isArabic ? 'مشاركة' : 'Share',
                icon: Icons.share_rounded,
                variant: FanoosButtonVariant.ghost,
                isChildMode: false,
                isArabic: isArabic,
                onPressed: () {
                  Navigator.of(context).pop();
                  showFanoosToast(
                    context,
                    message: isArabic
                        ? 'تم نسخ رابط المشاركة!'
                        : 'Share link ready!',
                    isArabic: isArabic,
                    type: FanoosToastType.info,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.number,
    required this.title,
    required this.preview,
    required this.isArabic,
  });

  final String number;
  final String title;
  final String preview;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: FanoosColors.parentBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: FanoosColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: FanoosTypography.numeric(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FanoosTypography.parentBody(
                    isArabic: isArabic,
                    size: 13,
                    weight: FontWeight.w700,
                  ),
                ),
                Text(
                  preview,
                  style: FanoosTypography.caption(
                    isArabic: false,
                    size: 12,
                    color: FanoosColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

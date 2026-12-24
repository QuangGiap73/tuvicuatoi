import 'package:flutter/material.dart';

import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_background.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../../../../core/birth/birth_profile.dart';
import 'onboarding_step_header.dart';

class OnboardingProfileStep extends StatelessWidget {
  const OnboardingProfileStep({
    required this.nameController,
    required this.gender,
    required this.calendar,
    required this.date,
    required this.hour,
    required this.onGender,
    required this.onCalendar,
    required this.onPickDate,
    required this.onPickHour,
    super.key,
  });

  final TextEditingController nameController;
  final BirthGender gender;
  final BirthCalendar calendar;
  final BirthDate? date;
  final BirthHour? hour;
  final ValueChanged<BirthGender> onGender;
  final ValueChanged<BirthCalendar> onCalendar;
  final VoidCallback onPickDate;
  final VoidCallback onPickHour;

  @override
  Widget build(BuildContext context) {
    final summary = date == null
        ? null
        : BirthSummary.fromYear(date!.year, gender);
    return Column(
      children: [
        const OnboardingStepHeader(
          eyebrow: 'BƯỚC 2 · NHẬP 1 LẦN DÙNG CẢ 5 TRỤ',
          title: 'Hồ Sơ Bản Mệnh',
          subtitle: 'Tự động đồng bộ Nạp Âm, Mệnh Quái & Vận Khí Hôm Nay.',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: HeritageFrame(
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Họ và tên khai sinh',
                  style: HeritageText.sans(
                    size: 11,
                    weight: 700,
                    color: HeritageColors.inkLabel,
                  ),
                ),
                const SizedBox(height: 6),
                _NameField(controller: nameController),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final item in BirthGender.values) ...[
                      if (item != BirthGender.values.first)
                        const SizedBox(width: 8),
                      Expanded(
                        child: HeritageCapsButton(
                          label: item.label,
                          size: HeritageCapsSize.pill,
                          expand: true,
                          tone: item == gender
                              ? HeritageTone.crimson
                              : HeritageTone.gold,
                          onPressed: () => onGender(item),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _DateRow(
                  date: date,
                  calendar: calendar,
                  onTap: onPickDate,
                  onCalendar: onCalendar,
                ),
                const SizedBox(height: 12),
                _HourRow(hour: hour, onTap: onPickHour),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const HeritageSectionTitle('BẢN MỆNH TRỰC TIẾP'),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _SummaryCard(summary: summary),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.field,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: Row(
      children: [
        const Icon(
          Icons.person_outline_rounded,
          size: 16,
          color: HeritageColors.bronze,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 100,
            cursorColor: HeritageColors.crimson,
            style: HeritageText.sans(size: 12.5, weight: 600),
            decoration: InputDecoration(
              isCollapsed: true,
              // Theme tối của app tô nền và viền cho mọi ô nhập; ô này nằm
              // trong khung vàng nên phải tắt hết.
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              counterText: '',
              hintText: 'Nguyễn Văn A',
              hintStyle: HeritageText.sans(
                size: 12.5,
                color: HeritageColors.inkMuted.withValues(alpha: .6),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.date,
    required this.calendar,
    required this.onTap,
    required this.onCalendar,
  });

  final BirthDate? date;
  final BirthCalendar calendar;
  final VoidCallback onTap;
  final ValueChanged<BirthCalendar> onCalendar;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.fieldTight,
    padding: EdgeInsets.zero,
    child: Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 4, 12),
              child: _FieldText(
                caption: 'NGÀY SINH',
                value: date?.toString(),
                placeholder: 'Chạm để chọn',
              ),
            ),
          ),
        ),
        for (final item in BirthCalendar.values)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: HeritageCapsButton(
              label: item.label,
              size: HeritageCapsSize.pill,
              tone: item == calendar ? HeritageTone.crimson : HeritageTone.gold,
              onPressed: () => onCalendar(item),
            ),
          ),
        const SizedBox(width: 8),
      ],
    ),
  );
}

class _HourRow extends StatelessWidget {
  const _HourRow({required this.hour, required this.onTap});

  final BirthHour? hour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HeritageFrame(
    style: HeritageFrameStyle.field,
    padding: EdgeInsets.zero,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 20, 14),
      child: Row(
        children: [
          Expanded(
            child: _FieldText(
              caption: 'GIỜ SINH (12 CANH GIỜ)',
              value: hour?.label,
              placeholder: 'Chạm để chọn canh giờ',
            ),
          ),
          Text(
            'Chọn',
            style: HeritageText.sans(
              size: 11,
              weight: 700,
              color: HeritageColors.crimson,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: HeritageColors.crimson,
          ),
        ],
      ),
    ),
  );
}

class _FieldText extends StatelessWidget {
  const _FieldText({
    required this.caption,
    required this.value,
    required this.placeholder,
  });

  final String caption;
  final String? value;
  final String placeholder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        caption,
        style: HeritageText.sans(
          size: 10,
          weight: 600,
          color: HeritageColors.bronze,
          letterSpacing: .4,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        value ?? placeholder,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: HeritageText.sans(
          size: 12,
          weight: 700,
          color: value == null
              ? HeritageColors.inkMuted.withValues(alpha: .65)
              : HeritageColors.ink,
        ),
      ),
    ],
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final BirthSummary? summary;

  @override
  Widget build(BuildContext context) {
    final data = summary;
    return HeritageFrame(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 26),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              'TỨ TRỤ & NẠP ÂM ĐỒNG BỘ',
              style: HeritageText.sans(
                size: 10,
                weight: 700,
                color: HeritageColors.bronze,
                letterSpacing: .6,
              ),
            ),
            const SizedBox(height: 8),
            if (data == null)
              Text(
                'Chọn ngày sinh để xem bản mệnh của bạn.',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 12,
                  color: HeritageColors.inkMuted,
                ),
              )
            else ...[
              Text(
                '${data.canChi} · ${data.napAm}',
                textAlign: TextAlign.center,
                style: HeritageText.serif(
                  size: 15,
                  color: HeritageColors.crimson,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${data.polarity} · Cung ${data.palaceName} '
                '${data.palaceElement}',
                textAlign: TextAlign.center,
                style: HeritageText.sans(
                  size: 11,
                  weight: 600,
                  color: const Color(0xFF4E3A2F),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Bước 3 ---

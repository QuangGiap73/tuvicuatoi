import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_birth_sheets.dart';
import '../../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/pt_request.dart';
import '../../state/pt_profile_state.dart';
import '../providers/pt_analysis_provider.dart';
import 'pt_year_field.dart';

/// Mở bảng "Thông tin nhà" từ dưới lên. Bảng sửa trên **bản nháp**: chỉ khi bấm
/// "Lưu và xem bản đồ" mới ghi vào hồ sơ (một lần gọi phân tích duy nhất) rồi
/// gọi [onSaved]; bấm ✕ hoặc vuốt xuống thì bỏ nháp.
Future<void> showPtHouseSheet(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback onSaved,
}) {
  final profile = ref.read(ptProfileProvider);
  final account = PtProfileController.ownerFromSession(
    ref.read(authControllerProvider).asData?.value,
  );
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _HouseSheet(
      initial: profile,
      account: account,
      onSave: (draft) {
        ref
            .read(ptProfileProvider.notifier)
            .applyHouse(
              buildYear: draft.buildYear,
              annualYear: draft.annualYear,
              birth: draft.birth,
              gender: draft.gender,
            );
        Navigator.of(sheetContext).pop();
        onSaved();
      },
    ),
  );
}

class _HouseSheet extends StatefulWidget {
  const _HouseSheet({
    required this.initial,
    required this.account,
    required this.onSave,
  });

  final PtHouseProfile initial;

  /// Ngày sinh + giới tính của tài khoản, null nếu khách hoặc chưa khai đủ.
  final (BirthDate, PtGender)? account;
  final ValueChanged<PtHouseProfile> onSave;

  @override
  State<_HouseSheet> createState() => _HouseSheetState();
}

class _HouseSheetState extends State<_HouseSheet> {
  late PtHouseProfile _draft = widget.initial;

  /// Cho phép lưu khi chưa khai gia chủ (xóa) hoặc khai đủ cả hai.
  bool get _canSave => !_draft.ownerIncomplete;

  Future<void> _pickBirth() async {
    final picked = await showBirthDateSheet(
      context,
      calendar: BirthCalendar.solar,
      initial: _draft.birth,
    );
    if (picked != null && mounted) {
      setState(
        () => _draft = _draft.withOwner(birth: picked, gender: _draft.gender),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    final buildField = PtYearField(
      label: 'Năm xây, dọn vào ở',
      value: _draft.buildYear,
      min: PtHouseProfile.minBuildYear,
      max: PtHouseProfile.maxBuildYear,
      onChanged: (y) => setState(() => _draft = _draft.copyWith(buildYear: y)),
    );
    final annualField = PtYearField(
      label: 'Năm muốn xem',
      value: _draft.annualYear,
      min: PtHouseProfile.minAnnualYear,
      max: PtHouseProfile.maxAnnualYear,
      onChanged: (y) => setState(() => _draft = _draft.copyWith(annualYear: y)),
    );
    final account = widget.account;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5E8CE), Color(0xFFEAD5AE)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: HeritageColors.gold, width: 1.5),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: HeritageColors.gold.withValues(alpha: .6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Thông tin nhà',
                        style: HeritageText.serif(
                          size: 17,
                          color: HeritageColors.ink,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Đóng, không lưu',
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.close_rounded,
                            color: HeritageColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Expanded(child: _FieldLabel('Ngày sinh của bạn')),
                    if (account != null)
                      Semantics(
                        button: true,
                        label: 'Lấy ngày sinh và giới tính từ hồ sơ',
                        excludeSemantics: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(
                            () => _draft = _draft.withOwner(
                              birth: account.$1,
                              gender: account.$2,
                            ),
                          ),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 32),
                            padding: const EdgeInsets.only(left: 10, bottom: 6),
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Lấy từ hồ sơ',
                              style: HeritageText.sans(
                                size: 11,
                                weight: 700,
                                color: HeritageColors.crimson,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                _BirthBox(birth: _draft.birth, onTap: _pickBirth),
                const SizedBox(height: 14),
                const _FieldLabel('Giới tính'),
                _GenderButtons(
                  selected: _draft.gender,
                  onSelect: (g) => setState(
                    () => _draft = _draft.withOwner(
                      birth: _draft.birth,
                      gender: g,
                    ),
                  ),
                ),
                if (!_canSave) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Nhập đủ ngày/tháng/năm sinh và giới tính để xem 4 hướng hợp tuổi.',
                    style: HeritageText.sans(
                      size: 11,
                      color: HeritageColors.crimson,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, box) {
                    // Rất hẹp hoặc chữ lớn: xếp dọc.
                    if (scaled || box.maxWidth < 270) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildField,
                          const SizedBox(height: 12),
                          annualField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: buildField),
                        const SizedBox(width: 12),
                        Expanded(child: annualField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                HeritageCapsButton(
                  label: 'Lưu và xem bản đồ',
                  expand: true,
                  shrinkLabel: true,
                  onPressed: _canSave ? () => widget.onSave(_draft) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nhãn chữ thường đậm của các ô trong bảng.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 6),
    child: Text(
      text,
      style: HeritageText.sans(
        size: 13,
        weight: 700,
        color: HeritageColors.ink,
        height: 1.25,
      ),
    ),
  );
}

/// Ô ngày sinh: số căn trái, biểu tượng lịch bên phải; bấm mở bánh xe chọn ngày.
class _BirthBox extends StatelessWidget {
  const _BirthBox({required this.birth, required this.onTap});

  final BirthDate? birth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: birth == null
        ? 'Ngày sinh, chưa chọn. Bấm để chọn.'
        : 'Ngày sinh ${birth!.display}. Bấm để sửa.',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: HeritageColors.silkIvory,
          border: Border.all(color: HeritageColors.gold),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                birth?.display ?? 'Chọn ngày sinh',
                style: HeritageText.sans(
                  size: 15,
                  weight: 500,
                  color: birth == null
                      ? HeritageColors.inkMuted
                      : HeritageColors.ink,
                ),
              ),
            ),
            const Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: HeritageColors.inkLabel,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Hai nút giới tính tách rời: nút đang chọn đỏ son, nút kia nền kem viền vàng.
class _GenderButtons extends StatelessWidget {
  const _GenderButtons({required this.selected, required this.onSelect});

  final PtGender? selected;
  final ValueChanged<PtGender> onSelect;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Giới tính gia chủ',
    child: Row(
      children: [
        for (final g in PtGender.values) ...[
          if (g != PtGender.values.first) const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: true,
              selected: g == selected,
              label: g.label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(g),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: g == selected
                        ? HeritageColors.crimson
                        : HeritageColors.silkIvory,
                    border: Border.all(
                      color: g == selected
                          ? HeritageColors.crimson
                          : HeritageColors.gold,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    g.label,
                    style: HeritageText.sans(
                      size: 14,
                      weight: 700,
                      color: g == selected
                          ? HeritageColors.onCrimson
                          : HeritageColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

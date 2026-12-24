import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../../core/theme/heritage_tokens.dart';
import '../../../../core/widgets/heritage/heritage_frame.dart';
import '../providers/profile_providers.dart';

/// Thẻ báo "Đồng bộ Tứ Trụ & Phong Thủy": cho người dùng thấy Nạp Âm và Mệnh
/// Quái sẽ tính lại theo ngày sinh và giới tính đang chọn. Chỉ thẻ này vẽ lại
/// khi hai lựa chọn đó đổi.
class BirthSyncCard extends ConsumerWidget {
  const BirthSyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (date, gender) = ref.watch(
      profileEditControllerProvider.select((s) => (s.date, s.gender)),
    );
    return HeritageFrame(
      style: HeritageFrameStyle.cardCompact,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
      fillWidth: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PersonDisc(),
          const SizedBox(width: 12),
          Expanded(
            child: _SyncText(date: date, gender: gender),
          ),
        ],
      ),
    );
  }
}

class _PersonDisc extends StatelessWidget {
  const _PersonDisc();

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFDF9), Color(0xFFF8E7C5)],
      ),
      border: Border.all(color: HeritageColors.gold),
    ),
    child: const Icon(
      Icons.person_outline_rounded,
      size: 16,
      color: HeritageColors.crimson,
    ),
  );
}

class _SyncText extends StatelessWidget {
  const _SyncText({required this.date, required this.gender});

  final BirthDate? date;
  final BirthGender? gender;

  /// "Nạp Âm (Tuyền Trung Thủy) và Mệnh Quái (Khôn Thổ)", rút gọn dần khi
  /// chưa đủ ngày sinh hoặc giới tính.
  String get _derived {
    final birth = date;
    if (birth == null) return 'Nạp Âm và Mệnh Quái';
    final napAm = BirthSummary.fromSolarDate(birth, BirthGender.male).napAm;
    final person = gender;
    if (person == null) return 'Nạp Âm ($napAm) và Mệnh Quái';
    final summary = BirthSummary.fromSolarDate(birth, person);
    return 'Nạp Âm ($napAm) và Mệnh Quái '
        '(${summary.palaceName} ${summary.palaceElement})';
  }

  @override
  Widget build(BuildContext context) {
    final base = HeritageText.sans(
      size: 11,
      color: const Color(0xFF4E3A2F),
    ).copyWith(height: 1.55);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(
            text: 'Đồng bộ Tứ Trụ & Phong Thủy: ',
            style: base.copyWith(
              fontWeight: FontWeight.w700,
              color: HeritageColors.crimson,
            ),
          ),
          TextSpan(
            text:
                'Chỉnh sửa thông tin sinh 1 lần sẽ tự động tính lại '
                '$_derived cho cả 5 trụ cột.',
          ),
        ],
      ),
    );
  }
}

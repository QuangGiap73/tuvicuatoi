import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import 'widgets/settings_experience_card.dart';
import 'widgets/settings_language_card.dart';

/// SH-08 Cài Đặt Ứng Dụng: ngôn ngữ và các công tắc trải nghiệm.
class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => HeritageScaffold(
    title: 'Cài Đặt Ứng Dụng',
    // Trang này là nơi bật/tắt hoa rơi nên không rắc hoa lên chính nó.
    showPetals: false,
    onBack: () =>
        context.canPop() ? context.pop() : context.go(AppRoute.wallet),
    body: const HeritageScrollBody(
      child: Column(
        children: [
          SettingsLanguageCard(),
          SizedBox(height: 18),
          HeritageSectionTitle('TRẢI NGHIỆM THIỀN & ĐỌC SỚ'),
          SizedBox(height: 14),
          SettingsExperienceCard(),
        ],
      ),
    ),
  );
}

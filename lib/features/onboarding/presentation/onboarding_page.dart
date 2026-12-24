import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/falling_petals.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/birth/birth_profile.dart';
import 'controllers/onboarding_seen_controller.dart';
import '../../../core/widgets/heritage/heritage_birth_sheets.dart';
import 'widgets/onboarding_parts.dart';
import 'widgets/onboarding_interests_step.dart';
import 'widgets/onboarding_options.dart';
import 'widgets/onboarding_profile_step.dart';
import 'widgets/onboarding_reminders_step.dart';

/// AU-02: Onboarding "Bản Mệnh" gồm 3 bước.
///
/// "Bỏ qua" nhảy thẳng tới bước 3 (bước cuối, nơi người dùng vào app hoặc sang
/// đăng nhập). Dữ liệu nhập ở các bước hiện chỉ giữ trong trang; chưa lưu hay
/// đồng bộ lên máy chủ.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _lastStep = 3;

  final _name = TextEditingController();
  var _step = 1;
  var _forward = true;

  var _language = OnboardingLanguage.vi;
  final _pillars = <OnboardingPillar>{
    OnboardingPillar.tuVi,
    OnboardingPillar.tueChi,
  };
  var _gender = BirthGender.male;
  var _calendar = BirthCalendar.solar;
  BirthDate? _date;
  BirthHour? _hour;
  final _reminders = <OnboardingReminder>{
    OnboardingReminder.fortune,
    OnboardingReminder.dream,
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    if (step == _step) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = step > _step;
      _step = step;
    });
  }

  /// Hoàn tất onboarding rồi rời trang. Ghi cờ "đã xem" trước để lần mở app
  /// sau không hiện lại.
  Future<void> _finish(String location) async {
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    if (!mounted) return;
    context.go(location);
  }

  void _selectLanguage(OnboardingLanguage language) {
    if (language != OnboardingLanguage.vi) {
      // Ứng dụng mới có tiếng Việt; không đổi lựa chọn để khỏi gây hiểu nhầm.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ngôn ngữ này sẽ sớm được hỗ trợ.'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    setState(() => _language = language);
  }

  void _toggle<T>(Set<T> set, T value) => setState(() {
    if (!set.remove(value)) set.add(value);
  });

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final picked = await showBirthDateSheet(
      context,
      calendar: _calendar,
      initial: _date,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickHour() async {
    FocusScope.of(context).unfocus();
    final picked = await showBirthHourSheet(context, selected: _hour);
    if (picked != null && mounted) setState(() => _hour = picked);
  }

  Widget _buildStep() => switch (_step) {
    1 => OnboardingInterestsStep(
      language: _language,
      pillars: _pillars,
      onLanguage: _selectLanguage,
      onTogglePillar: (pillar) => _toggle(_pillars, pillar),
    ),
    2 => OnboardingProfileStep(
      nameController: _name,
      gender: _gender,
      calendar: _calendar,
      date: _date,
      hour: _hour,
      onGender: (value) => setState(() => _gender = value),
      onCalendar: (value) => setState(() {
        _calendar = value;
        // Âm lịch có tháng 30 ngày nên chỉnh lại ngày nếu đang vượt giới hạn.
        final date = _date;
        if (date != null) {
          final max = BirthDate.maxDay(value, date.month, date.year);
          if (date.day > max) {
            _date = BirthDate(day: max, month: date.month, year: date.year);
          }
        }
      }),
      onPickDate: _pickDate,
      onPickHour: _pickHour,
    ),
    _ => OnboardingRemindersStep(
      reminders: _reminders,
      onToggle: (item) => _toggle(_reminders, item),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      // Ở bước 2–3, nút Back của hệ thống quay lại bước trước.
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        backgroundColor: HeritageColors.parchmentMid,
        body: HeritageBackground(
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(
                      step: _step,
                      total: _lastStep,
                      onSkip: () => _goTo(_lastStep),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: _transition,
                          // Mặc định AnimatedSwitcher căn giữa con theo chiều
                          // dọc; cần neo lên đỉnh và phủ kín vùng nội dung.
                          layoutBuilder: (current, previous) => Stack(
                            fit: StackFit.expand,
                            children: [...previous, ?current],
                          ),
                          child: SingleChildScrollView(
                            key: ValueKey(_step),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 480,
                                ),
                                child: _buildStep(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _BottomBar(
                      step: _step,
                      lastStep: _lastStep,
                      showLoginLink: !keyboardOpen,
                      onBack: () => _goTo(_step - 1),
                      onNext: () => _step == _lastStep
                          ? _finish(AppRoute.home)
                          : _goTo(_step + 1),
                      onLogin: () => _finish(AppRoute.login),
                    ),
                  ],
                ),
              ),
              // Hoa rơi phủ trên cùng, không chặn thao tác chạm.
              const Positioned.fill(child: FallingPetals()),
            ],
          ),
        ),
      ),
    );
  }

  /// Trượt nhẹ theo chiều chuyển bước: bước mới vào từ phía đang tiến tới,
  /// bước cũ thoát ngược lại.
  Widget _transition(Widget child, Animation<double> animation) {
    final incoming = child.key == ValueKey(_step);
    final dx = (_forward ? 1 : -1) * (incoming ? .06 : -.06);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: Offset(dx, 0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.step,
    required this.total,
    required this.onSkip,
  });

  final int step;
  final int total;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
    child: Row(
      children: [
        Expanded(
          child: OnboardingProgressBar(step: step, total: total),
        ),
        const SizedBox(width: 10),
        Text(
          '$step/$total',
          style: HeritageText.sans(
            size: 10.5,
            weight: 700,
            color: HeritageColors.bronze,
          ),
        ),
        const SizedBox(width: 10),
        // Giữ chỗ ở bước cuối để thanh tiến độ không đổi chiều rộng.
        Visibility(
          visible: step < total,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: HeritageCapsButton(
            label: 'Bỏ qua',
            size: HeritageCapsSize.pill,
            tone: HeritageTone.gold,
            onPressed: onSkip,
          ),
        ),
      ],
    ),
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.step,
    required this.lastStep,
    required this.showLoginLink,
    required this.onBack,
    required this.onNext,
    required this.onLogin,
  });

  final int step;
  final int lastStep;
  final bool showLoginLink;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final next = HeritageCapsButton(
      label: step == lastStep ? 'Khai Mở Trang Chủ' : 'Tiếp Tục Hành Trình',
      trailing: Icons.chevron_right_rounded,
      expand: true,
      onPressed: onNext,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (step == 1)
            next
          else
            Row(
              children: [
                HeritageCapsButton(
                  label: 'Quay lại',
                  tone: HeritageTone.gold,
                  onPressed: onBack,
                ),
                const SizedBox(width: 8),
                Expanded(child: next),
              ],
            ),
          if (showLoginLink)
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Đã có tài khoản? ',
                  style: HeritageText.sans(
                    size: 11.5,
                    weight: 500,
                    color: HeritageColors.inkMuted,
                  ),
                ),
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onLogin();
                  },
                  child: Padding(
                    // Mở rộng vùng chạm cho đủ 44dp.
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Đăng nhập ngay',
                      style: HeritageText.sans(
                        size: 11.5,
                        weight: 700,
                        color: HeritageColors.crimson,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

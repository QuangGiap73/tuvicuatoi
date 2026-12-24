import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/heritage_tokens.dart';
import '../../../core/widgets/heritage/heritage_background.dart';
import '../../../core/widgets/heritage/heritage_caps_button.dart';
import '../../../core/widgets/heritage/heritage_frame.dart';
import '../../../core/widgets/heritage/heritage_scaffold.dart';
import '../../../core/widgets/heritage/heritage_snack.dart';
import '../../../core/widgets/heritage/heritage_text_field.dart';
import '../domain/birth_profile_form.dart';
import 'providers/profile_providers.dart';
import 'widgets/birth_date_hour_row.dart';
import 'widgets/birth_gender_picker.dart';
import 'widgets/birth_sync_card.dart';
import 'widgets/phone_input_formatter.dart';

/// SH-05 Hồ Sơ Bản Mệnh Chung: một form duy nhất cho họ tên, số điện thoại và
/// thông tin sinh; lưu một lần để Tứ Trụ, Phong Thủy và lập lá số dùng chung.
class BirthProfilePage extends ConsumerStatefulWidget {
  const BirthProfilePage({super.key});

  @override
  ConsumerState<BirthProfilePage> createState() => _BirthProfilePageState();
}

class _BirthProfilePageState extends ConsumerState<BirthProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final initial = BirthProfileForm.fromUser(ref.read(currentProfileProvider));
    _name = TextEditingController(text: initial.fullName);
    _phone = TextEditingController(text: groupPhone(initial.phone));
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoute.wallet);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(profileEditControllerProvider.notifier);
    final form = controller.currentForm(
      fullName: _name.text,
      phone: _phone.text,
    );
    if (!controller.isDirty(form)) {
      showHeritageSnack(context, 'Hồ sơ chưa có thay đổi nào.');
      _leave();
      return;
    }
    final saved = await controller.submit(form);
    if (!mounted || !saved) return;
    showHeritageSnack(context, 'Đã lưu hồ sơ bản mệnh.');
    _leave();
  }

  @override
  Widget build(BuildContext context) => HeritageScaffold(
    title: 'Hồ Sơ Bản Mệnh Chung',
    onBack: () {
      if (!ref.read(profileEditControllerProvider).isSubmitting) _leave();
    },
    body: HeritageScrollBody(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const BirthSyncCard(),
            const SizedBox(height: 16),
            HeritageFrame(
              fillWidth: true,
              padding: const EdgeInsets.fromLTRB(32, 30, 32, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: HeritageSectionTitle('THÔNG TIN BẢN MỆNH'),
                  ),
                  const SizedBox(height: 16),
                  HeritageTextField(
                    controller: _name,
                    label: 'Họ và Tên',
                    hint: 'Nguyễn Văn A',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [LengthLimitingTextInputFormatter(100)],
                    validator: (value) =>
                        BirthProfileForm(fullName: value ?? '').nameError,
                  ),
                  const SizedBox(height: 14),
                  HeritageTextField(
                    controller: _phone,
                    label: 'Số điện thoại',
                    hint: 'Ví dụ 0912 345 678',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    inputFormatters: const [PhoneInputFormatter()],
                    validator: (value) => BirthProfileForm(
                      phone: BirthProfileForm.digitsOnly(value),
                    ).phoneError,
                  ),
                  const SizedBox(height: 14),
                  const BirthDateHourRow(),
                  const SizedBox(height: 16),
                  const BirthGenderPicker(),
                  const SizedBox(height: 18),
                  _SaveArea(onSave: _submit),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SaveArea extends ConsumerWidget {
  const _SaveArea({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (submitting, error) = ref.watch(
      profileEditControllerProvider.select(
        (s) => (s.isSubmitting, s.errorMessage),
      ),
    );
    return Column(
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: HeritageText.sans(
                size: 11,
                weight: 600,
                color: const Color(0xFFB3261E),
              ),
            ),
          ),
        HeritageCapsButton(
          label: submitting ? 'Đang lưu…' : 'Lưu Thay Đổi',
          leading: submitting ? null : Icons.check_rounded,
          expand: true,
          fontSize: 12.5,
          onPressed: submitting ? null : onSave,
        ),
      ],
    );
  }
}

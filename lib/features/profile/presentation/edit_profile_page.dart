import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mystic_colors.dart';
import '../../../core/widgets/mystic_back_button.dart';
import '../../../core/widgets/mystic_date_picker_dialog.dart';
import '../../../core/widgets/mystic_scaffold.dart';
import 'controllers/avatar_update_controller.dart';
import 'providers/profile_providers.dart';
import 'widgets/avatar_picker_sheet.dart';
import 'widgets/mystic_profile_save_button.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late String _birthTimeValue;
  late int _selectedBirthHour;
  String _gender = 'OTHER';

  static const _birthHours = <(int, String)>[
    (23, 'Giờ Tý (23:00 - 00:59)'),
    (1, 'Giờ Sửu (01:00 - 02:59)'),
    (3, 'Giờ Dần (03:00 - 04:59)'),
    (5, 'Giờ Mão (05:00 - 06:59)'),
    (7, 'Giờ Thìn (07:00 - 08:59)'),
    (9, 'Giờ Tỵ (09:00 - 10:59)'),
    (11, 'Giờ Ngọ (11:00 - 12:59)'),
    (13, 'Giờ Mùi (13:00 - 14:59)'),
    (15, 'Giờ Thân (15:00 - 16:59)'),
    (17, 'Giờ Dậu (17:00 - 18:59)'),
    (19, 'Giờ Tuất (19:00 - 20:59)'),
    (21, 'Giờ Hợi (21:00 - 22:59)'),
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentProfileProvider);
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _dateController = TextEditingController(text: user?.birthDate ?? '');
    _birthTimeValue = user?.birthTime?.trim() ?? '';
    final parsedHour = int.tryParse(_birthTimeValue.split(':').first) ?? 23;
    _selectedBirthHour = _nearestBirthHour(parsedHour);
    _timeController = TextEditingController(
      text: _birthTimeValue.isEmpty
          ? ''
          : _labelForBirthHour(_selectedBirthHour),
    );
    final gender = user?.gender?.toUpperCase();
    if (gender == 'MALE' || gender == 'NAM') _gender = 'MALE';
    if (gender == 'FEMALE' || gender == 'NỮ') _gender = 'FEMALE';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(profileSubmittingProvider);
    final errorMessage = ref.watch(profileEditErrorProvider);
    final user = ref.watch(currentProfileProvider);
    return MysticScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: const Color(0x66031224),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: MysticBackButton(onPressed: isLoading ? null : context.pop),
        title: const Text(
          'Chỉnh sửa hồ sơ',
          style: TextStyle(
            color: Color(0xFFFFDA76),
            fontFamily: 'serif',
            fontSize: 27,
            height: 1,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            shadows: [Shadow(color: Color(0xAAAD7419), blurRadius: 7)],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            _EditableAvatarSection(
              name: user?.fullName ?? '',
              avatarUrl: user?.avatarUrl,
              onPressed: _changeAvatar,
            ),
            const SizedBox(height: 16),
            _field(
              controller: _nameController,
              label: 'Họ và tên',
              icon: Icons.person_outline_rounded,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Vui lòng nhập họ và tên'
                  : null,
            ),
            const SizedBox(height: 10),
            _field(
              controller: _phoneController,
              label: 'Số điện thoại',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (phone.isEmpty) return null;
                return RegExp(r'^\+?[0-9]{9,15}$').hasMatch(phone)
                    ? null
                    : 'Số điện thoại chưa hợp lệ';
              },
            ),
            const SizedBox(height: 10),
            _field(
              controller: _dateController,
              label: 'Ngày sinh',
              icon: Icons.calendar_month_outlined,
              readOnly: true,
              onTap: _pickDate,
            ),
            const SizedBox(height: 10),
            _field(
              controller: _timeController,
              label: 'Giờ sinh',
              icon: Icons.schedule_rounded,
              readOnly: true,
              onTap: _pickTime,
            ),
            const SizedBox(height: 10),
            _GenderSelector(
              initialValue: _gender,
              enabled: !isLoading,
              onChanged: (value) => _gender = value,
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 14),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: MysticColors.error),
              ),
            ],
            const SizedBox(height: 24),
            MysticProfileSaveButton(
              label: 'Lưu thay đổi hồ sơ',
              isLoading: isLoading,
              onPressed: isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeAvatar() async {
    FocusScope.of(context).unfocus();
    final source = await showAvatarPickerSheet(context);
    if (source == null || !mounted) return;
    final success = await ref
        .read(avatarUpdateControllerProvider.notifier)
        .selectAndUpload(source);
    if (!mounted) return;
    final state = ref.read(avatarUpdateControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Cập nhật ảnh đại diện thành công.'
              : state.errorMessage ?? 'Không thể cập nhật ảnh đại diện.',
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) => TextFormField(
    controller: controller,
    readOnly: readOnly,
    onTap: onTap,
    keyboardType: keyboardType,
    validator: validator,
    textInputAction: TextInputAction.next,
    cursorColor: const Color(0xFFFFD566),
    style: const TextStyle(
      color: Color(0xFFF4EEE0),
      fontSize: 15.5,
      fontWeight: FontWeight.w500,
    ),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFAAAEB7), fontSize: 14),
      floatingLabelStyle: const TextStyle(
        color: Color(0xFFC9B990),
        fontSize: 12,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFFFFCC4F), size: 22),
      prefixIconConstraints: const BoxConstraints(minWidth: 57),
      filled: true,
      fillColor: const Color(0xD909192B),
      contentPadding: const EdgeInsets.fromLTRB(0, 14, 16, 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xFF7D7465), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xFFE0B347), width: 1.25),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: MysticColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: MysticColors.error, width: 1.25),
      ),
    ),
  );

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_dateController.text) ?? DateTime(2000);
    final selected = await showDialog<DateTime>(
      context: context,
      barrierColor: const Color(0xCC00050A),
      builder: (context) => MysticDatePickerDialog(
        initialDate: initial,
        firstDate: DateTime(1900),
        lastDate: DateUtils.dateOnly(DateTime.now()),
        title: 'Chọn ngày sinh',
        showTodayButton: false,
      ),
    );
    if (selected == null) return;
    _dateController.text =
        '${selected.year.toString().padLeft(4, '0')}-'
        '${selected.month.toString().padLeft(2, '0')}-'
        '${selected.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xCC00050A),
      builder: (context) => _BirthHourPickerSheet(
        options: _birthHours,
        selectedHour: _selectedBirthHour,
      ),
    );
    if (selected == null) return;
    _selectedBirthHour = selected;
    _birthTimeValue = '${selected.toString().padLeft(2, '0')}:00';
    _timeController.text = _labelForBirthHour(selected);
  }

  static int _nearestBirthHour(int hour) {
    final normalized = hour.clamp(0, 23);
    if (normalized == 0) return 23;
    return normalized.isEven ? normalized - 1 : normalized;
  }

  static String _labelForBirthHour(int hour) => _birthHours
      .firstWhere((item) => item.$1 == hour, orElse: () => _birthHours.first)
      .$2;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final success = await ref
        .read(profileEditControllerProvider.notifier)
        .submit(
          fullName: _nameController.text,
          phone: _phoneController.text,
          birthDate: _dateController.text,
          birthTime: _birthTimeValue,
          gender: _gender,
        );
    if (!mounted || !success) return;
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Cập nhật hồ sơ thành công.')),
    );
  }
}

class _EditableAvatarSection extends ConsumerWidget {
  const _EditableAvatarSection({
    required this.name,
    required this.avatarUrl,
    required this.onPressed,
  });

  final String name;
  final String? avatarUrl;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatar = ref.watch(
      avatarUpdateControllerProvider.select(
        (state) => (isBusy: state.isBusy, previewPath: state.previewPath),
      ),
    );
    return RepaintBoundary(
      child: _EditableAvatar(
        name: name,
        avatarUrl: avatarUrl,
        previewPath: avatar.previewPath,
        isLoading: avatar.isBusy,
        onPressed: avatar.isBusy ? null : onPressed,
      ),
    );
  }
}

class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({
    required this.name,
    required this.avatarUrl,
    required this.previewPath,
    required this.isLoading,
    required this.onPressed,
  });

  final String name;
  final String? avatarUrl;
  final String? previewPath;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final preview = previewPath?.trim();
    final url = avatarUrl?.trim();
    final fallback = ColoredBox(
      color: const Color(0xFF7B16B1),
      child: Center(
        child: Text(
          name.trim().isEmpty
              ? 'T'
              : name.trim().characters.first.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );

    Widget image;
    if (preview != null && preview.isNotEmpty) {
      image = Image.file(
        File(preview),
        fit: BoxFit.cover,
        cacheWidth: 360,
        cacheHeight: 360,
        filterQuality: FilterQuality.low,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (url != null &&
        url.isNotEmpty &&
        !url.toLowerCase().endsWith('.svg')) {
      image = Image.network(
        url,
        fit: BoxFit.cover,
        cacheWidth: 240,
        cacheHeight: 240,
        filterQuality: FilterQuality.low,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      image = fallback;
    }

    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Thay đổi ảnh đại diện',
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox.square(
              dimension: 122,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0x00FFDF72), Color(0x44FFCF45)],
                      ),
                      border: Border.all(
                        color: const Color(0xFFFFD04F),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55E8B635),
                          blurRadius: 10,
                          spreadRadius: -1,
                        ),
                        BoxShadow(
                          color: Color(0x223399FF),
                          blurRadius: 12,
                          spreadRadius: -4,
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFF0A6)),
                      ),
                      child: ClipOval(child: image),
                    ),
                  ),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xA0020A10),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 23,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: MysticColors.paleGold,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Positioned(
                      right: 3,
                      bottom: 5,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFB98720), Color(0xFF68430B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFFE18A),
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0xAA000000), blurRadius: 5),
                          ],
                        ),
                        child: const Icon(
                          Icons.photo_camera_rounded,
                          color: Color(0xFFFFF0C6),
                          size: 19,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.edit_rounded, size: 16),
          label: Text(isLoading ? 'Đang cập nhật...' : 'Thay ảnh đại diện'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFFD76A),
            side: const BorderSide(color: Color(0xFFB78A2D)),
            backgroundColor: const Color(0x99091420),
            padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 7),
            visualDensity: VisualDensity.compact,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _GenderSelector extends StatefulWidget {
  const _GenderSelector({
    required this.initialValue,
    required this.enabled,
    required this.onChanged,
  });

  final String initialValue;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<_GenderSelector> createState() => _GenderSelectorState();
}

class _GenderSelectorState extends State<_GenderSelector> {
  late String _value;
  var _expanded = false;

  static const _items = <(String, String, IconData)>[
    ('MALE', 'Nam', Icons.male_rounded),
    ('FEMALE', 'Nữ', Icons.female_rounded),
    ('OTHER', 'Khác', Icons.transgender_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant _GenderSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _value = widget.initialValue;
    }
  }

  void _toggle() => setState(() => _expanded = !_expanded);

  void _select(String value) {
    setState(() {
      _value = value;
      _expanded = false;
    });
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.enabled ? _toggle : null,
          borderRadius: BorderRadius.circular(17),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xE7102034), Color(0xE7081628)],
              ),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: _expanded
                    ? const Color(0xFFD0A53D)
                    : const Color(0xFF7D7465),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17),
              child: Row(
                children: [
                  const Icon(
                    Icons.transgender_rounded,
                    color: Color(0xFFFFCC4F),
                    size: 23,
                  ),
                  const SizedBox(width: 16),
                  Container(width: 1, height: 25, color: Color(0xFF63583F)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Giới tính: ${_genderLabel(_value)}',
                      style: const TextStyle(
                        color: Color(0xFFB9BBC1),
                        fontSize: 15.5,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? .5 : 0,
                    duration: const Duration(milliseconds: 140),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFFFFD45F),
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (_expanded)
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF2152539), Color(0xF4081628)],
            ),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xFF8A6C34)),
            boxShadow: const [
              BoxShadow(color: Color(0x44000000), blurRadius: 6),
            ],
          ),
          child: Column(
            children: [
              for (final item in _items)
                _GenderOption(
                  icon: item.$3,
                  label: item.$2,
                  selected: _value == item.$1,
                  enabled: widget.enabled,
                  onTap: () => _select(item.$1),
                ),
              const _GenderOrnament(),
            ],
          ),
        ),
    ],
  );

  static String _genderLabel(String value) => switch (value) {
    'MALE' => 'Nam',
    'FEMALE' => 'Nữ',
    _ => 'Khác',
  };
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0x665B4524), Color(0x33322216)],
                )
              : null,
          border: selected ? Border.all(color: const Color(0x665E4B29)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFFCF54), size: 22),
            const SizedBox(width: 17),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFFFFF2D0)
                      : const Color(0xFFD7D8DD),
                  fontSize: 15.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? const Color(0xFFFFD25F) : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? const Color(0xFFFFE69B)
                      : const Color(0xFF6D7787),
                  width: 1.3,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Color(0xFF4A350C),
                    )
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}

class _GenderOrnament extends StatelessWidget {
  const _GenderOrnament();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Expanded(child: Divider(color: Color(0x335F8DB0))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '✦  ☽  ●  ☾  ✦',
            style: TextStyle(color: Color(0xFFD8AD46), fontSize: 11),
          ),
        ),
        Expanded(child: Divider(color: Color(0x335F8DB0))),
      ],
    ),
  );
}

class _BirthHourPickerSheet extends StatelessWidget {
  const _BirthHourPickerSheet({
    required this.options,
    required this.selectedHour,
  });

  final List<(int, String)> options;
  final int selectedHour;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * .72),
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF14283D), Color(0xFF081725), Color(0xFF050E18)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFFC99B35), width: 1.2),
          boxShadow: const [
            BoxShadow(color: Color(0x77000000), blurRadius: 12),
            BoxShadow(color: Color(0x22C99735), blurRadius: 7),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 9),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFB69A61),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 13, 20, 4),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: Color(0xFFFFD15B),
                    size: 24,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Chọn giờ sinh',
                      style: TextStyle(
                        color: Color(0xFFFFE4A0),
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 11),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Chọn một trong 12 khung giờ địa chi',
                  style: TextStyle(color: Color(0xFFAAA993), fontSize: 12.5),
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0x557F642C)),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 14),
                itemCount: options.length,
                separatorBuilder: (_, _) => const SizedBox(height: 5),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final selected = option.$1 == selectedHour;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(option.$1),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 47,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? const LinearGradient(
                                  colors: [
                                    Color(0x665D4725),
                                    Color(0x332B2116),
                                  ],
                                )
                              : const LinearGradient(
                                  colors: [
                                    Color(0x66142638),
                                    Color(0x33071320),
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFD2A63C)
                                : const Color(0x444E6A79),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 31,
                              height: 31,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected
                                    ? const Color(0xFF9A6B15)
                                    : const Color(0xFF10283A),
                                border: Border.all(
                                  color: const Color(0xFFB48A35),
                                ),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Color(0xFFFFE4A0),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                option.$2,
                                style: TextStyle(
                                  color: selected
                                      ? const Color(0xFFFFE5A1)
                                      : const Color(0xFFE1DED5),
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFFFFD15B),
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

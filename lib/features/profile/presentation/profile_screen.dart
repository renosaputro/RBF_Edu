import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../dashboard/presentation/dashboard_provider.dart';
import '../../progress/presentation/progress_provider.dart';
import '../../subjects/presentation/subjects_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Widget _buildAvatar({
    String? photoBase64,
    String? photoPath,
    required double size,
  }) {
    if (photoBase64 != null && photoBase64.isNotEmpty) {
      try {
        final bytes = base64Decode(photoBase64);
        return CircleAvatar(
          radius: size / 2,
          backgroundImage: MemoryImage(bytes),
        );
      } catch (_) {}
    }

    if (!kIsWeb &&
        photoPath != null &&
        photoPath.isNotEmpty &&
        File(photoPath).existsSync()) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: FileImage(File(photoPath)),
      );
    }

    return RbfEduIcon(size: size);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final stats = ref.watch(progressStatsProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          if (user == null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const RbfEduIcon(size: 72),
                    const SizedBox(height: 12),
                    Text(
                      'Belum Masuk',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Masuk untuk simpan progres dan riwayat kuis.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Ubah foto dan profil siswa',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(44),
                        onTap: () => _showEditProfileDialog(context, ref, user),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            _buildAvatar(
                              photoBase64: user.photoBase64,
                              photoPath: user.photoPath,
                              size: 80,
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withValues(
                            alpha: isDark ? 0.35 : 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${user.jenjang} • Kelas ${user.kelas}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.navy,
                        ),
                      ),
                    ),
                    if (user.bio?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 10),
                      Text(
                        user.bio!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: mutedColor),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatPill(
                          value: '${stats?.completedLessons ?? 0}',
                          label: 'Materi',
                        ),
                        _StatPill(
                          value: '${user.totalStudyMinutes}m',
                          label: 'Belajar',
                        ),
                        _StatPill(
                          value: '${user.xpPoints}',
                          label: 'XP',
                        ),
                        _StatPill(
                          value: '${user.streakDays}h',
                          label: 'Streak',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _showEditProfileDialog(context, ref, user),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Profil'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Biodata Siswa',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    _ProfileInfoRow(
                      icon: Icons.school_outlined,
                      label: 'Asal Sekolah',
                      value: user.schoolName,
                    ),
                    _ProfileInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Kota / Kabupaten',
                      value: user.city,
                    ),
                    _ProfileInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Nomor HP',
                      value: user.phone,
                    ),
                    _ProfileInfoRow(
                      icon: Icons.flag_outlined,
                      label: 'Target Belajar',
                      value: user.learningGoal,
                    ),
                    _ProfileInfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Bergabung',
                      value: DateFormat('dd MMM yyyy').format(user.createdAt),
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode Gelap'),
              value: themeMode == ThemeMode.dark,
              onChanged: (_) =>
                  ref.read(themeModeProvider.notifier).toggleTheme(),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_reset_rounded),
              title: const Text('Ganti Kata Sandi'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showChangePasswordDialog(context, ref),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.offline_pin_outlined),
              title: const Text('Materi Offline'),
              subtitle: Text(
                '${stats?.downloadedLessonsCount ?? 0} materi tersimpan',
              ),
              onTap: () {
                ref.read(subjectsViewModeProvider.notifier).state =
                    SubjectsViewMode.offline;
                GoRouter.maybeOf(context)?.go('/subjects');
              },
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(
        user: user,
        avatarBuilder: ({
          String? photoBase64,
          String? photoPath,
          required double size,
        }) =>
            _buildAvatar(
          photoBase64: photoBase64,
          photoPath: photoPath,
          size: size,
        ),
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
      BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
  }
}

class _EditProfileDialog extends ConsumerStatefulWidget {
  const _EditProfileDialog({
    required this.user,
    required this.avatarBuilder,
  });

  final UserModel user;
  final Widget Function({
    String? photoBase64,
    String? photoPath,
    required double size,
  }) avatarBuilder;

  @override
  ConsumerState<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends ConsumerState<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _schoolCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _goalCtrl;
  late final TextEditingController _bioCtrl;

  late String _jenjang;
  late int _kelas;
  String? _photoPath;
  String? _photoBase64;
  bool _clearPhoto = false;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameCtrl = TextEditingController(text: u.name);
    _schoolCtrl = TextEditingController(text: u.schoolName ?? '');
    _cityCtrl = TextEditingController(text: u.city ?? '');
    _phoneCtrl = TextEditingController(text: u.phone ?? '');
    _goalCtrl = TextEditingController(text: u.learningGoal ?? '');
    _bioCtrl = TextEditingController(text: u.bio ?? '');
    _jenjang = u.jenjang;
    _kelas = u.kelas;
    _photoPath = u.photoPath;
    _photoBase64 = u.photoBase64;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _schoolCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _goalCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _clearPhoto = false;
      _photoPath = picked.path;
      if (bytes.lengthInBytes <= 350 * 1024) {
        _photoBase64 = base64Encode(bytes);
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });

    final updated = widget.user.copyWith(
      name: _nameCtrl.text.trim(),
      schoolName: _schoolCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      learningGoal: _goalCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      photoPath: _clearPhoto ? null : _photoPath,
      photoBase64: _clearPhoto ? null : _photoBase64,
      clearPhoto: _clearPhoto,
      jenjang: _jenjang,
      kelas: _kelas,
    );

    final err = await ref.read(authProvider.notifier).updateUserProfile(updated);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _saveError = err;
      });
      return;
    }

    ref.read(selectedJenjangFilterProvider.notifier).state = _jenjang;
    ref.read(selectedKelasFilterProvider.notifier).state = _kelas;
    ref.invalidate(subjectsListProvider);
    ref.invalidate(recommendedLessonsProvider);
    ref.invalidate(progressStatsProvider);

    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.pop(context);
    messenger?.showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kelasList = AppConstants.kelasByJenjang[_jenjang] ?? [7, 8, 9];
    if (!kelasList.contains(_kelas)) {
      _kelas = kelasList.first;
    }
    final hasPhoto = !_clearPhoto &&
        ((_photoBase64 != null && _photoBase64!.isNotEmpty) ||
            (!kIsWeb &&
                _photoPath != null &&
                _photoPath!.isNotEmpty &&
                File(_photoPath!).existsSync()));

    return AlertDialog(
      title: const Text('Edit Profil'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(40),
                onTap: _saving ? null : _pickPhoto,
                child: Column(
                  children: [
                    widget.avatarBuilder(
                      photoBase64: _clearPhoto ? null : _photoBase64,
                      photoPath: _clearPhoto ? null : _photoPath,
                      size: 68,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ubah Foto Profil',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.primaryDarkSurface
                            : AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasPhoto)
                TextButton(
                  onPressed: _saving
                      ? null
                      : () {
                          setState(() {
                            _clearPhoto = true;
                            _photoPath = null;
                            _photoBase64 = null;
                          });
                        },
                  child: const Text('Hapus Foto'),
                ),
              if (_saveError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _saveError!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 12.5,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (val) => (val == null || val.trim().length < 2)
                    ? 'Nama minimal 2 karakter'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _schoolCtrl,
                decoration: const InputDecoration(labelText: 'Asal Sekolah'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cityCtrl,
                decoration:
                    const InputDecoration(labelText: 'Kota / Kabupaten'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP',
                  hintText: '08xxxxxxxxxx',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _goalCtrl,
                decoration: const InputDecoration(
                  labelText: 'Target Belajar',
                  hintText: 'Contoh: Persiapan UTBK / Nilai 90',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio Singkat'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _jenjang,
                decoration: const InputDecoration(labelText: 'Jenjang'),
                items: AppConstants.jenjangList
                    .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                    .toList(),
                onChanged: _saving
                    ? null
                    : (v) {
                        if (v != null) {
                          setState(() {
                            _jenjang = v;
                            _kelas = AppConstants.kelasByJenjang[v]!.first;
                          });
                        }
                      },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: _kelas,
                decoration: const InputDecoration(labelText: 'Kelas'),
                items: kelasList
                    .map((k) =>
                        DropdownMenuItem(value: k, child: Text('Kelas $k')))
                    .toList(),
                onChanged: _saving
                    ? null
                    : (v) {
                        if (v != null) setState(() => _kelas = v);
                      },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_newCtrl.text.length < 6) {
      setState(() => _error = 'Kata sandi baru minimal 6 karakter');
      return;
    }
    if (_newCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Konfirmasi kata sandi tidak cocok');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await ref.read(authProvider.notifier).changePassword(
          currentPassword: _currentCtrl.text,
          newPassword: _newCtrl.text,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.pop(context);
    messenger?.showSnackBar(
      const SnackBar(content: Text('Kata sandi berhasil diperbarui.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ganti Kata Sandi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              ),
            ),
          TextField(
            controller: _currentCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Kata Sandi Saat Ini'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _newCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _confirmCtrl,
            obscureText: true,
            decoration: const InputDecoration(
                labelText: 'Ulangi Kata Sandi'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final clean = value?.trim();
    final hasValue = clean != null && clean.isNotEmpty;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                const SizedBox(height: 1),
                Text(
                  hasValue ? clean : 'Belum diisi',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hasValue
                        ? theme.colorScheme.onSurface
                        : muted,
                    fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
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

class _StatPill extends StatelessWidget {
  const _StatPill({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

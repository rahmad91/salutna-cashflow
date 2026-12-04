import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/core/utils/responsive.dart';
import 'package:proyekakhir_app/data/models/local_user.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_event.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null && mounted) {
      context
          .read<AuthBloc>()
          .add(UpdateProfileRequested(avatarPath: pickedFile.path));
    }
  }

  void _handleLogout() {
    context.read<AuthBloc>().add(LogoutRequested());
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama Lengkap'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              Navigator.pop(dialogCtx);
              if (name.isNotEmpty) {
                context
                    .read<AuthBloc>()
                    .add(UpdateProfileRequested(name: name));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Nama profil berhasil diperbarui'),
                    backgroundColor: AppTheme.income,
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AppAuthState>(
          builder: (context, authState) {
            LocalUser? user;
            if (authState is AuthAuthenticated) {
              user = authState.user;
            } else if (authState is AuthSuccess) {
              user = authState.user;
            }

            final name = user?.name ?? 'Pengguna Salutna';
            final email = user?.email ?? '-';
            final avatarPath = user?.avatarPath;

            return SingleChildScrollView(
              child: ResponsiveContainer(
                maxWidth: 720,
                padding: Responsive.pagePadding(context),
                child: Column(
                  children: [
                    // Profile Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusLg),
                      ),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 3),
                                ),
                                child: ClipOval(
                                  child: avatarPath == null ||
                                          avatarPath.isEmpty
                                      ? Image.asset(
                                          'assets/images/avatar-square.png',
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                        )
                                      : (kIsWeb
                                          ? Image.network(
                                              avatarPath,
                                              width: 88,
                                              height: 88,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.file(
                                              File(avatarPath),
                                              width: 88,
                                              height: 88,
                                              fit: BoxFit.cover,
                                            )),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: InkWell(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 16,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: () => _showEditNameDialog(name),
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                tooltip: 'Ubah nama',
                              ),
                            ],
                          ),
                          Text(
                            email,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Account Info Card
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusLg),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.person_outline_rounded,
                                color: AppTheme.primary),
                            title: const Text('Nama Lengkap'),
                            subtitle: Text(name),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _showEditNameDialog(name),
                          ),
                          const Divider(height: 1, color: AppTheme.border),
                          ListTile(
                            leading: const Icon(Icons.mail_outline_rounded,
                                color: AppTheme.primary),
                            title: const Text('Email Terdaftar'),
                            subtitle: Text(email),
                          ),
                          const Divider(height: 1, color: AppTheme.border),
                          const ListTile(
                            leading: Icon(Icons.storage_rounded,
                                color: AppTheme.income),
                            title: Text('Penyimpanan Lokal'),
                            subtitle: Text('Database SQLite aktif di perangkat'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Logout Button
                    OutlinedButton.icon(
                      onPressed: _handleLogout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.expense,
                        side: const BorderSide(color: AppTheme.expense),
                        minimumSize: const Size(double.infinity, 52),
                      ),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

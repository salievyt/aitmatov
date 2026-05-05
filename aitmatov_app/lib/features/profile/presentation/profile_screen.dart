import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../auth/bloc/auth_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final result = await context.read<AuthRepository>().getCurrentUser();
    result.fold(
      (failure) => setState(() => _isLoading = false),
      (user) => setState(() {
        _user = user;
        _isLoading = false;
      }),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход из аккаунта'),
        content: const Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            context.go('/login');
          }
        },
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _user == null
                ? const Center(child: Text('Не удалось загрузить профиль'))
                : ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: theme.colorScheme.primary,
                              child: Text(
                                _user!.firstName.isNotEmpty ? _user!.firstName[0] : '?',
                                style: const TextStyle(fontSize: 32, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _user!.fullName,
                              style: theme.textTheme.headlineSmall?.copyWith(fontSize: 20),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _user!.email ?? _user!.phone ?? '',
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.school_outlined),
                              title: const Text('Роль'),
                              subtitle: Text(_user!.role),
                            ),
                            const Divider(height: 1),
                            if (_user!.classLevel != null)
                              ListTile(
                                leading: const Icon(Icons.class_outlined),
                                title: const Text('Класс'),
                                subtitle: Text('${_user!.classLevel} класс'),
                              ),
                            if (_user!.school != null && _user!.school!.isNotEmpty)
                              ListTile(
                                leading: const Icon(Icons.location_city_outlined),
                                title: const Text('Школа'),
                                subtitle: Text(_user!.school!),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _showLogoutDialog,
                          icon: const Icon(Icons.logout),
                          label: const Text('Выйти из аккаунта'),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

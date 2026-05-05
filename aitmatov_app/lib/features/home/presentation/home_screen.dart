import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/empty_state_widget.dart';
import '../../../domain/entities/subject.dart';
import '../../../domain/repositories/subject_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Subject> _subjects = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await context.read<SubjectRepository>().getSubjects();
    result.fold(
      (failure) => setState(() => _error = failure.message),
      (subjects) => setState(() => _subjects = subjects),
    );
    setState(() => _isLoading = false);
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Фильтр', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.school),
                  title: const Text('По классу'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.book),
                  title: const Text('По предмету'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.auto_stories),
                  title: const Text('Темы Айтматова'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aitmatov Digital'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSubjects,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? EmptyStateWidget(
                    icon: Icons.error_outline,
                    title: 'Ошибка загрузки',
                    subtitle: _error!,
                    buttonText: 'Повторить',
                    onPressed: _loadSubjects,
                  )
                : _subjects.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.menu_book,
                        title: 'Нет предметов',
                        subtitle: 'Пока не добавлено ни одного предмета',
                      )
                    : CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: GestureDetector(
                                onTap: () => context.push('/aitmatov'),
                                child: Card(
                                  color: theme.colorScheme.secondary.withOpacity(0.15),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.auto_stories, color: theme.colorScheme.secondary, size: 40),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Мир Айтматова', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                              const SizedBox(height: 4),
                                              Text('Касандра, экология, память', style: theme.textTheme.bodySmall),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.arrow_forward_ios, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            sliver: SliverToBoxAdapter(
                              child: Text('Предметы', style: theme.textTheme.titleMedium),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.all(16.0),
                            sliver: SliverGrid(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.4,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final subject = _subjects[index];
                                  return GestureDetector(
                                    onTap: () => context.push('/subjects/${subject.slug}'),
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _iconFromName(subject.icon),
                                              size: 32,
                                              color: theme.colorScheme.primary,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              subject.name,
                                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                childCount: _subjects.length,
                              ),
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }

  IconData _iconFromName(String? name) {
    switch (name) {
      case 'calculate':
        return Icons.calculate;
      case 'science':
        return Icons.science;
      case 'history':
        return Icons.history_edu;
      case 'book':
        return Icons.book;
      case 'nature':
        return Icons.nature;
      case 'language':
        return Icons.language;
      default:
        return Icons.school;
    }
  }
}

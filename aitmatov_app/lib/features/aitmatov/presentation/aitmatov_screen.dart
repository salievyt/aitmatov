import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/empty_state_widget.dart';

class AitmatovScreen extends StatelessWidget {
  const AitmatovScreen({super.key});

  final List<_AitmatovSection> _sections = const [
    _AitmatovSection(
      icon: Icons.done_outlined,
      title: 'Под куполом Касандры',
      subtitle: 'Миф, судьба и выбор',
      color: Color(0xFFD4A373),
    ),
    _AitmatovSection(
      icon: Icons.forest_outlined,
      title: 'Экология и будущее',
      subtitle: 'Природа в творчестве Айтматова',
      color: Color(0xFF81B29A),
    ),
    _AitmatovSection(
      icon: Icons.military_tech_outlined,
      title: 'Память и война',
      subtitle: 'История через призму поколений',
      color: Color(0xFFE07A5F),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мир Айтматова'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Чингиз Айтматов — голос кыргызской души, писатель-миротворец, чьи произведения затрагивают вечные темы: любовь, природу, войну и человечность.',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.8)),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final section = _sections[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${section.title} — скоро')),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: section.color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(section.icon, color: section.color, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(section.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text(section.subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
                childCount: _sections.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: EmptyStateWidget(
                icon: Icons.auto_stories,
                title: 'Курсы Айтматова',
                subtitle: 'Здесь появятся интерактивные курсы по творчеству писателя',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AitmatovSection {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _AitmatovSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

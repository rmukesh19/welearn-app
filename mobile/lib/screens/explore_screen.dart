import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';
import 'course_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _categories = const ['All', 'Design', 'Data', 'Code', 'Business'];
  String _selectedCategory = 'All';
  String _query = '';
  bool _loading = false;

  void _selectCategory(String cat) async {
    setState(() {
      _selectedCategory = cat;
      _loading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final filtered = app.courses.where((c) {
      final matchesCat =
          _selectedCategory == 'All' || c.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q) ||
          c.instructor.name.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    final featured = app.courses.where((c) => c.featured).toList();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.refreshAll,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
          Text('Explore', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Course, topic or teacher',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.wlSurface,
                  borderRadius: BorderRadius.circular(WeLearnRadii.control),
                  border: Border.all(color: context.wlBorder),
                ),
                child: Icon(Icons.tune_rounded, color: context.wlText, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => WeLearnChip(
                label: _categories[i],
                selected: _selectedCategory == _categories[i],
                onTap: () => _selectCategory(_categories[i]),
              ),
            ),
          ),
          const SizedBox(height: 22),

          if (_loading) ...[
            const SkeletonBox(height: 200, radius: 16),
            const SizedBox(height: 16),
            const SkeletonBox(height: 92, radius: 16),
            const SizedBox(height: 12),
            const SkeletonBox(height: 92, radius: 16),
          ] else ...[
            Text('Featured this week',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 235,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final c = featured[i];
                  return SizedBox(
                    width: 260,
                    child: WeLearnCard(
                      padding: EdgeInsets.zero,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CourseDetailScreen(course: c),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WeLearnCourseArt(
                            style: c.artStyle,
                            height: 140,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(WeLearnRadii.card),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text('with ${c.instructor.name}',
                                    style:
                                        Theme.of(context).textTheme.labelSmall),
                                const SizedBox(height: 6),
                                Text(
                                  '★ ${c.rating} · ${c.durationLabel} · ${c.level}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text('All courses', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final c in filtered) ...[
              WeLearnCard(
                padding: const EdgeInsets.all(12),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CourseDetailScreen(course: c),
                  ),
                ),
                child: Row(
                  children: [
                    WeLearnCourseArt(
                      style: c.artStyle,
                      width: 68,
                      height: 68,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.category,
                              style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 2),
                          Text(c.title,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            '★ ${c.rating} · ${c.durationLabel} · ${c.level}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
      ),
    );
  }
}

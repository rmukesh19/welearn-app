import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';
import 'certificate_screen.dart';
import 'course_detail_screen.dart';
import 'lesson_player_screen.dart';
import 'progress_screen.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  int _tab = 0; // 0 = In progress, 1 = Completed, 2 = Saved

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.courses.where((c) {
      if (_tab == 0) return c.enrolled && !c.completed;
      if (_tab == 1) return c.completed;
      return c.saved;
    }).toList();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.refreshAll,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Courses', style: Theme.of(context).textTheme.displaySmall),
              IconButton(
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProgressScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              WeLearnChip(
                label: 'In progress',
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              const SizedBox(width: 8),
              WeLearnChip(
                label: 'Completed',
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
              const SizedBox(width: 8),
              WeLearnChip(
                label: 'Saved',
                selected: _tab == 2,
                onTap: () => setState(() => _tab = 2),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (list.isEmpty)
            WeLearnCard(
              child: Text(
                'No courses in this tab yet.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            for (final c in list) ...[
              WeLearnCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => c.completed
                        ? const CertificateScreen()
                        : c.enrolled
                            ? LessonPlayerScreen(course: c)
                            : CourseDetailScreen(course: c),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        WeLearnCourseArt(
                          style: c.artStyle,
                          width: 56,
                          height: 56,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.title,
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                c.completed
                                    ? 'Completed · View certificate'
                                    : 'Next: ${c.nextLessonTitle}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WeLearnProgressBar(
                      value: c.progress,
                      color: c.completed ? context.wlSuccess : context.wlAction,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${c.completedLessons} of ${c.totalLessons} lessons',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        if (c.offline)
                          Row(
                            children: [
                              Icon(Icons.download_done_rounded,
                                  size: 14, color: context.wlSecondary),
                              const SizedBox(width: 4),
                              Text('Offline',
                                  style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
      ),
    );
  }
}

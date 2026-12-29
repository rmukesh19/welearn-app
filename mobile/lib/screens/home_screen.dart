import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_animations.dart';
import '../../widgets/welearn_components.dart';
import 'course_detail_screen.dart';
import 'lesson_player_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final continueCourse = app.continueLearningCourse;
    final recommended = app.courses.where((c) => !c.enrolled).toList();
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.refreshAll,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saturday, 26 December',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hello, ${app.user.firstName}',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => app.setTab(4),
                child: WeLearnAvatar(
                  initials: app.user.initials,
                  size: 40,
                  bg: WeLearnColors.coral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Sun streak card
          WeLearnFadeSlide(
            delay: const Duration(milliseconds: 60),
            child: WeLearnTapScale(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressScreen()),
              ),
              child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: WeLearnColors.sun,
                borderRadius: BorderRadius.circular(WeLearnRadii.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          color: WeLearnColors.night, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${app.user.streakDays} days in a row',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: WeLearnColors.night,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            Text(
                              'One lesson keeps it going today.',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: const Color(0xFF3E3616)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: WeLearnColors.night),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final active = app.user.streakWeek[i];
                      return Container(
                        width: 34,
                        height: 30,
                        decoration: BoxDecoration(
                          color: active ? WeLearnColors.night : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          days[i],
                          style: TextStyle(
                            color: active ? Colors.white : WeLearnColors.night,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          ),
          const SizedBox(height: 24),

          Text('Continue learning',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          WeLearnCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LessonPlayerScreen(course: continueCourse),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WeLearnCourseArt(
                  style: continueCourse.artStyle,
                  height: 120,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(WeLearnRadii.card),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(continueCourse.title,
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(continueCourse.nextLessonTitle,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      WeLearnProgressBar(value: continueCourse.progress),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${continueCourse.completedLessons} of ${continueCourse.totalLessons} lessons',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          Text(
                            continueCourse.nextLessonDuration,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      WeLearnButton(
                        label: 'Resume lesson',
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                LessonPlayerScreen(course: continueCourse),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recommended for you',
                  style: Theme.of(context).textTheme.headlineMedium),
              TextButton(
                onPressed: () => app.setTab(1),
                child: Text('See all', style: TextStyle(color: context.wlAction)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recommended.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, i) {
                final c = recommended[i];
                return SizedBox(
                  width: 220,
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
                          height: 110,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(WeLearnRadii.card),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'with ${c.instructor.name}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 15, color: WeLearnColors.sun),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${c.rating} · ${c.durationLabel}',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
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
        ],
      ),
      ),
    );
  }
}

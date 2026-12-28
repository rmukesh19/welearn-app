import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/welearn_models.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';
import 'lesson_player_screen.dart';

class CourseDetailScreen extends StatelessWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final current = app.courses.firstWhere((c) => c.id == course.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              current.saved ? Icons.bookmark : Icons.bookmark_border,
              color: current.saved ? context.wlAction : context.wlText,
            ),
            onPressed: () => app.toggleCourseSaved(current.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Stack(
            alignment: Alignment.bottomLeft,
            children: [
              WeLearnCourseArt(
                style: current.artStyle,
                height: 190,
                borderRadius: BorderRadius.circular(WeLearnRadii.card),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LessonPlayerScreen(course: current),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Watch preview'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WeLearnColors.night,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(current.title, style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(current.subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: '${current.rating} (${current.ratingCount} ratings)',
                bg: context.wlSoftFill,
                fg: context.wlText,
                icon: Icons.star_rounded,
              ),
              StatusPill(
                label: current.level,
                bg: context.wlSoftFill,
                fg: context.wlText,
              ),
              StatusPill(
                label: current.durationLabel,
                bg: context.wlSoftFill,
                fg: context.wlText,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Your instructor', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          WeLearnCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    WeLearnAvatar(
                      initials: current.instructor.initials,
                      bg: WeLearnColors.mint,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(current.instructor.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(current.instructor.role,
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(current.instructor.bio,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Syllabus', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${current.totalLessons} lessons, ${current.durationLabel} of video plus practice',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < current.lessons.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    leading: Icon(
                      current.lessons[i].completed
                          ? Icons.check_circle
                          : current.lessons[i].current
                              ? Icons.play_circle_fill
                              : Icons.radio_button_unchecked,
                      color: current.lessons[i].completed
                          ? context.wlSuccess
                          : current.lessons[i].current
                              ? context.wlAction
                              : context.wlSecondary,
                    ),
                    title: Text(current.lessons[i].title,
                        style: Theme.of(context).textTheme.titleMedium),
                    trailing: Text(current.lessons[i].duration,
                        style: Theme.of(context).textTheme.labelSmall),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LessonPlayerScreen(course: current),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: WeLearnButton(
            label: current.enrolled ? 'Resume course' : 'Enroll now',
            onPressed: () {
              if (!current.enrolled) app.enrollCourse(current.id);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LessonPlayerScreen(course: current),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

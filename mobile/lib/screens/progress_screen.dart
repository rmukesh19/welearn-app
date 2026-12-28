import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';
import 'certificate_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final enrolled = app.courses.where((c) => c.enrolled).toList();
    final maxMin = 32.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('This week', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Text('1 h 46 min', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final mins = app.user.weeklyMinutes[i];
                final h = (mins / maxMin * 90).clamp(4.0, 90.0);
                final isToday = i == 5;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (mins > 0)
                      Text('$mins',
                          style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: h,
                      decoration: BoxDecoration(
                        color: isToday
                            ? context.wlAction
                            : context.wlSoftFill,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      days[i],
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                            color: isToday ? context.wlText : context.wlSecondary,
                          ),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 28),
          Text('Skill milestones',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < enrolled.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    leading: WeLearnCircularProgress(
                      value: enrolled[i].progress,
                      size: 38,
                      strokeWidth: 4,
                      color: enrolled[i].completed
                          ? context.wlSuccess
                          : context.wlAction,
                      child: enrolled[i].completed
                          ? Icon(Icons.check, size: 16, color: context.wlSuccess)
                          : null,
                    ),
                    title: Text(enrolled[i].title,
                        style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text(
                      enrolled[i].completed
                          ? 'Completed'
                          : '${enrolled[i].totalLessons - enrolled[i].completedLessons} lessons to certificate',
                    ),
                    trailing: Text(
                      '${enrolled[i].progressPercent}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    onTap: enrolled[i].completed
                        ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const CertificateScreen()),
                            )
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Badges', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: app.badges.map((b) {
              final bg = b.color == 'sun'
                  ? WeLearnColors.sun
                  : b.color == 'lilac'
                      ? WeLearnColors.lilac
                      : context.wlSoftFill;
              final icon = b.icon == 'flame'
                  ? Icons.local_fire_department_rounded
                  : b.icon == 'cert'
                      ? Icons.workspace_premium_rounded
                      : Icons.lock_outline_rounded;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                      child: Icon(
                        icon,
                        size: 28,
                        color: b.unlocked ? WeLearnColors.night : context.wlSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      b.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.wlText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (b.subtitle != null)
                      Text(
                        b.subtitle!,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';
import 'auth/security_screen.dart';
import 'offline_downloads_screen.dart';
import 'progress_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Profile', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 20),
          Row(
            children: [
              WeLearnAvatar(
                initials: app.user.initials,
                size: 56,
                bg: WeLearnColors.coral,
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.user.name,
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text(app.user.email,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bar_chart_rounded),
                  title: const Text('Progress and certificates'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProgressScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Offline downloads'),
                  subtitle: Text('${app.totalOfflineMb} MB on this phone'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OfflineDownloadsScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Security'),
                  subtitle: Text(
                    app.user.twoStepEnabled
                        ? 'Two-step verification is on'
                        : 'Two-step verification is off',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SecurityScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              value: app.darkMode,
              onChanged: app.toggleDarkMode,
            ),
          ),
          const SizedBox(height: 24),
          Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Daily reminder'),
                  subtitle: const Text('Every day at 19:00'),
                  value: app.user.dailyReminder,
                  onChanged: (v) => app.toggleNotification(dailyReminder: v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Live classes'),
                  subtitle: const Text('15 minutes before the start'),
                  value: app.user.liveClasses,
                  onChanged: (v) => app.toggleNotification(liveClasses: v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Replies to my questions'),
                  value: app.user.questionReplies,
                  onChanged: (v) => app.toggleNotification(questionReplies: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(
                app.backendConnected
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_off_rounded,
                color: app.backendConnected
                    ? context.wlSuccess
                    : context.wlSecondary,
              ),
              title: Text(
                app.backendConnected
                    ? 'Connected · Live API'
                    : 'Offline demo mode',
              ),
              subtitle: Text(app.api.baseUrl, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: TextButton(
                onPressed: () async {
                  await app.refreshAll();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        app.backendConnected
                            ? 'Synced live data from server'
                            : 'Could not reach server',
                      ),
                    ),
                  );
                },
                child: const Text('Sync'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          WeLearnButton(
            label: 'Sign out',
            variant: WeLearnButtonVariant.dangerOutline,
            onPressed: app.signOut,
          ),
        ],
      ),
    );
  }
}

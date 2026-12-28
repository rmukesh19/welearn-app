import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';

class OfflineDownloadsScreen extends StatelessWidget {
  const OfflineDownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final downloads = app.courses.where((c) => c.offline).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Offline downloads')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${app.totalOfflineMb} MB',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          Text('used on this phone',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: downloads.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No downloaded courses.'),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < downloads.length; i++) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          leading: WeLearnCourseArt(
                            style: downloads[i].artStyle,
                            width: 44,
                            height: 44,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          title: Text(downloads[i].title),
                          subtitle: Text(
                            '${downloads[i].totalLessons} lessons, ${downloads[i].offlineSizeMb} MB',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                app.removeOfflineDownload(downloads[i].id),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.wifi_rounded),
              title: const Text('Download on Wi-Fi only'),
              value: app.user.wifiOnlyDownloads,
              onChanged: app.toggleWifiOnly,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';

class CertificateScreen extends StatelessWidget {
  const CertificateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cert = context.watch<AppState>().certificate;

    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WeLearnCourseArt(
                  style: 'speak',
                  height: 140,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(WeLearnRadii.card),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const WeLearnLogoMark(size: 24),
                          const SizedBox(width: 8),
                          Text('WeLearn',
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        cert.recipientName,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 6),
                      Text('completed',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        cert.courseTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cert.instructorName,
                                  style: Theme.of(context).textTheme.titleMedium),
                              Text(cert.instructorRole,
                                  style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(cert.issuedDate,
                                  style: Theme.of(context).textTheme.titleMedium),
                              Text('Issued',
                                  style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          WeLearnCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Public link',
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(cert.publicUrl,
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: 'https://${cert.publicUrl}'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Certificate link copied')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          WeLearnButton(
            label: 'Share certificate',
            icon: Icons.share_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ready to share ${cert.publicUrl}')),
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/welearn_models.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';
import 'quiz_screen.dart';

class LessonPlayerScreen extends StatefulWidget {
  final Course course;
  const LessonPlayerScreen({super.key, required this.course});

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  bool _playing = false;
  double _progress = 0.65;
  double _speed = 1.0;
  bool _captions = true;
  final List<String> _bookmarks = ['0:42'];

  void _showUpNextSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.wlSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Up next', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 6),
            Text('Name the insight',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('6 min · Lesson 8 of ${widget.course.totalLessons}',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            WeLearnButton(
              label: 'Play next lesson',
              onPressed: () {
                context.read<AppState>().completeLesson(widget.course.id);
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Stay here'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: WeLearnColors.night,
        foregroundColor: Colors.white,
        title: Text(
          widget.course.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          // Dark theater video surface
          Container(
            color: WeLearnColors.night,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 185,
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1F49),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              _StickyGroup(color: WeLearnColors.sun, label: 'Lost after\ncheckout'),
                              _StickyGroup(color: WeLearnColors.coral, label: 'Trust the\nreviews'),
                              _StickyGroup(color: WeLearnColors.mint, label: 'Ask a friend\nfirst'),
                            ],
                          ),
                          if (_captions) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Only now give each group a name.',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _playing = !_playing),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: WeLearnColors.sun,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: WeLearnColors.night,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: WeLearnColors.sun,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: WeLearnColors.sun,
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _progress,
                    onChanged: (v) => setState(() => _progress = v),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _playing ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                      ),
                      onPressed: () => setState(() => _playing = !_playing),
                    ),
                    const Text('1:29 / 2:00',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        _speed = _speed == 1.0 ? 1.25 : _speed == 1.25 ? 1.5 : 1.0;
                      }),
                      child: Text('${_speed}x',
                          style: const TextStyle(color: Colors.white)),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.closed_caption,
                        color: _captions ? WeLearnColors.sun : Colors.white54,
                      ),
                      onPressed: () => setState(() => _captions = !_captions),
                    ),
                    IconButton(
                      icon: const Icon(Icons.bookmark_add_outlined,
                          color: Colors.white),
                      onPressed: () => setState(() => _bookmarks.add('1:29')),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Lesson ${widget.course.completedLessons + 1} of ${widget.course.totalLessons}',
                    style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(widget.course.nextLessonTitle,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                WeLearnCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text('Lesson notes'),
                        trailing: const Icon(Icons.download_outlined),
                        onTap: () {},
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.quiz_outlined),
                        title: const Text('Take lesson quiz'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Videos & Learning Materials',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                if (widget.course.materials.isEmpty)
                  WeLearnCard(
                    child: Text(
                      'No extra materials uploaded yet. Add videos or PDFs in the WeLearn CRM.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else
                  WeLearnCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (int i = 0; i < widget.course.materials.length; i++) ...[
                          if (i > 0) const Divider(),
                          ListTile(
                            leading: Icon(
                              widget.course.materials[i].type == 'video'
                                  ? Icons.play_circle_fill_rounded
                                  : Icons.description_outlined,
                              color: widget.course.materials[i].type == 'video'
                                  ? context.wlAction
                                  : context.wlSecondary,
                            ),
                            title: Text(
                              widget.course.materials[i].title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${widget.course.materials[i].type.toUpperCase()} · ${widget.course.materials[i].duration}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                            onTap: () async {
                              final mat = widget.course.materials[i];
                              final uri = Uri.tryParse(mat.url);
                              if (uri != null &&
                                  (uri.scheme == 'http' || uri.scheme == 'https')) {
                                final ok = await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Could not open ${mat.url}'),
                                    ),
                                  );
                                }
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Opening ${mat.title}'),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                Text('Bookmarks', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _bookmarks
                      .map((b) => WeLearnChip(label: '▶ $b'))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: WeLearnButton(
            label: 'Next lesson',
            variant: WeLearnButtonVariant.secondary,
            onPressed: _showUpNextSheet,
          ),
        ),
      ),
    );
  }
}

class _StickyGroup extends StatelessWidget {
  final Color color;
  final String label;
  const _StickyGroup({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: List.generate(
            3,
            (_) => Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }
}

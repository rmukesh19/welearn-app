import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/welearn_models.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';

Color _avatarColor(String name) {
  switch (name) {
    case 'coral':
      return WeLearnColors.coral;
    case 'mint':
      return WeLearnColors.mint;
    case 'sun':
      return WeLearnColors.sun;
    case 'cobalt':
      return WeLearnColors.cobalt;
    default:
      return WeLearnColors.lilac;
  }
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _filter = 0; // 0 = All, 1 = My courses, 2 = Unanswered

  void _openAskModal() {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.wlSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ask a question',
                    style: Theme.of(context).textTheme.headlineMedium),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            Text('Posting in Group notes into themes',
                style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 16),
            Text('Question', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(hintText: 'What are you stuck on?'),
            ),
            const SizedBox(height: 14),
            Text('Details (optional)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            TextField(
              controller: bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Share context or what you already tried...',
              ),
            ),
            const SizedBox(height: 18),
            WeLearnButton(
              label: 'Post question',
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  context.read<AppState>().addCommunityQuestion(
                        title: titleCtrl.text.trim(),
                        body: bodyCtrl.text.trim(),
                      );
                  Navigator.of(ctx).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final enrolledIds = app.courses.where((c) => c.enrolled).map((c) => c.id).toSet();
    final filtered = app.questions.where((q) {
      if (_filter == 1) return enrolledIds.contains(q.courseId);
      if (_filter == 2) return !q.solved && q.replies.isEmpty;
      return true;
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
              Text('Community', style: Theme.of(context).textTheme.displaySmall),
              SizedBox(
                width: 82,
                height: 36,
                child: WeLearnButton(
                  label: 'Ask',
                  height: 36,
                  onPressed: _openAskModal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              WeLearnChip(
                label: 'All',
                selected: _filter == 0,
                onTap: () => setState(() => _filter = 0),
              ),
              const SizedBox(width: 8),
              WeLearnChip(
                label: 'My courses',
                selected: _filter == 1,
                onTap: () => setState(() => _filter = 1),
              ),
              const SizedBox(width: 8),
              WeLearnChip(
                label: 'Unanswered',
                selected: _filter == 2,
                onTap: () => setState(() => _filter = 2),
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (final q in filtered) ...[
            WeLearnCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuestionDetailScreen(questionId: q.id),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      WeLearnAvatar(
                        initials: q.authorInitials,
                        size: 32,
                        bg: _avatarColor(q.authorColor),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(q.authorName,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(q.timeAgo,
                              style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(q.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(q.context, style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => app.toggleQuestionUpvote(q.id),
                        child: StatusPill(
                          label: '${q.upvotes}',
                          icon: Icons.arrow_upward_rounded,
                          bg: q.upvoted ? context.wlAction : context.wlSoftFill,
                          fg: q.upvoted ? context.wlOnAction : context.wlText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(
                        label: '${q.replies.length}',
                        icon: Icons.chat_bubble_outline_rounded,
                        bg: context.wlSoftFill,
                        fg: context.wlText,
                      ),
                      const Spacer(),
                      if (q.solved)
                        StatusPill(
                          label: 'Solved',
                          icon: Icons.check_circle,
                          bg: context.wlSuccessSoft,
                          fg: context.wlSuccess,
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

class QuestionDetailScreen extends StatefulWidget {
  final String questionId;
  const QuestionDetailScreen({super.key, required this.questionId});

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  final _replyCtrl = TextEditingController();

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final CommunityQuestion q =
        app.questions.firstWhere((item) => item.id == widget.questionId);

    return Scaffold(
      appBar: AppBar(title: const Text('Question')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    WeLearnAvatar(
                      initials: q.authorInitials,
                      size: 36,
                      bg: _avatarColor(q.authorColor),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.authorName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(q.timeAgo,
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(q.title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(q.body, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(q.context, style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 24),
                Text('${q.replies.length} replies',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final r in q.replies) ...[
                  WeLearnCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            WeLearnAvatar(
                              initials: r.authorInitials,
                              size: 32,
                              bg: _avatarColor(r.authorColor),
                            ),
                            const SizedBox(width: 10),
                            Text(r.authorName,
                                style: Theme.of(context).textTheme.titleMedium),
                            if (r.isMentor) ...[
                              const SizedBox(width: 8),
                              StatusPill(
                                label: 'Mentor',
                                icon: Icons.verified,
                                bg: WeLearnColors.mint,
                                fg: WeLearnColors.night,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(r.body, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyCtrl,
                      decoration: const InputDecoration(hintText: 'Write a reply'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: context.wlAction,
                      foregroundColor: context.wlOnAction,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 20),
                    onPressed: () {
                      final text = _replyCtrl.text.trim();
                      if (text.isNotEmpty) {
                        app.addCommunityReply(q.id, text);
                        _replyCtrl.clear();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

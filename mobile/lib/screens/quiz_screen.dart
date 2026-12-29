import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  String? _selectedId;
  int _score = 0;
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    final questions = context.watch<AppState>().quiz;

    if (_finished) {
      final total = questions.length;
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz result')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  WeLearnCircularProgress(
                    value: _score / total,
                    size: 96,
                    strokeWidth: 8,
                    color: context.wlSuccess,
                    child: Text(
                      '$_score/$total',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good work',
                            style: Theme.of(context).textTheme.displaySmall),
                        const SizedBox(height: 6),
                        Text(
                          'Read the ones you missed, then retry whenever you like.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              WeLearnButton(
                label: 'Review answers',
                variant: WeLearnButtonVariant.secondary,
                onPressed: () => setState(() {
                  _index = 0;
                  _selectedId = null;
                  _finished = false;
                }),
              ),
              const Spacer(),
              WeLearnButton(
                label: 'Next lesson',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() {
                  _index = 0;
                  _score = 0;
                  _selectedId = null;
                  _finished = false;
                }),
                child: const Text('Retry quiz'),
              ),
            ],
          ),
        ),
      );
    }

    final q = questions[_index];
    final answered = _selectedId != null;
    final isCorrect = answered && _selectedId == q.correctId;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: WeLearnProgressBar(
          value: (_index + 1) / questions.length,
          height: 6,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_index + 1} of ${questions.length}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.prompt, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            for (final opt in q.options) ...[
              Builder(builder: (context) {
                final picked = _selectedId == opt.id;
                final isRight = opt.id == q.correctId;
                Color bg = context.wlSurface;
                Color border = context.wlBorder;
                Color badgeBg = context.wlSoftFill;
                Color badgeFg = context.wlText;
                Widget? badgeIcon;

                if (answered && isRight) {
                  bg = context.wlSuccessSoft;
                  border = context.wlSuccess;
                  badgeBg = context.wlSuccess;
                  badgeFg = Colors.white;
                  badgeIcon = const Icon(Icons.check, size: 16, color: Colors.white);
                } else if (answered && picked && !isRight) {
                  bg = context.wlErrorSoft;
                  border = context.wlError;
                  badgeBg = context.wlError;
                  badgeFg = Colors.white;
                  badgeIcon = const Icon(Icons.close, size: 16, color: Colors.white);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: answered
                        ? null
                        : () {
                            setState(() {
                              _selectedId = opt.id;
                              if (opt.id == q.correctId) _score++;
                            });
                          },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(WeLearnRadii.control),
                        border: Border.all(color: border, width: 1.4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: badgeIcon ??
                                Text(
                                  opt.id,
                                  style: TextStyle(
                                    color: badgeFg,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt.text,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
            const Spacer(),
            if (answered) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.wlSurface,
                  borderRadius: BorderRadius.circular(WeLearnRadii.card),
                  border: Border.all(
                    color: isCorrect ? context.wlSuccess : context.wlError,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect ? 'Correct' : 'Not quite',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: isCorrect ? context.wlSuccess : context.wlError,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(q.explanation,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 14),
                    WeLearnButton(
                      label: _index < questions.length - 1
                          ? 'Next question'
                          : 'See result',
                      onPressed: () {
                        if (_index < questions.length - 1) {
                          setState(() {
                            _index++;
                            _selectedId = null;
                          });
                        } else {
                          context
                              .read<AppState>()
                              .submitQuizScore(_score, questions.length);
                          setState(() => _finished = true);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

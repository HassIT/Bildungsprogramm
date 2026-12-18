import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

/// Wissen-Challenge: Wissenstand anzeigen und Fragen zu besuchten Knoten lösen.
String _knowledgeLabel(AppLocalizations l, KnowledgeLevel knowledge) {
switch (knowledge.level) {
  case 'neu':
    return l.challenge_levelNeu;
  case 'basis':
    return l.challenge_levelBasis;
  case 'fortgeschritten':
    return l.challenge_levelAdvanced;
  case 'experte':
    return l.challenge_levelExpert;
  default:
    return knowledge.label;
}
}


class ChallengeView extends StatefulWidget {
  const ChallengeView({super.key});

  @override
  State<ChallengeView> createState() => _ChallengeViewState();
}

class _ChallengeViewState extends State<ChallengeView> {
  late Future<ChallengeOverview> _future;
  late Future<List<LearningGroup>> _groupsFuture;
  String? _groupId;
  int _session = 0;

  @override
  void initState() {
    super.initState();
    _groupsFuture = context.read<GroupService>().fetchGroups();
    _future = _load();
  }

  Future<ChallengeOverview> _load() =>
      context.read<ChallengeService>().fetchChallenge(groupId: _groupId);

  void _reload() {
    setState(() {
      _session += 1;
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.challenge_title),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l.refresh,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          FutureBuilder<List<LearningGroup>>(
            future: _groupsFuture,
            builder: (context, snapshot) {
              final l = context.l10n;
              final groups = snapshot.data ?? const <LearningGroup>[];
              if (groups.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    const Icon(Icons.groups_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        key: ValueKey('challenge-group-$_groupId'),
                        initialValue: _groupId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l.challenge_groupLabel,
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l.challenge_personalOnly),
                          ),
                          for (final group in groups)
                            DropdownMenuItem<String?>(
                              value: group.id,
                              child: Text(
                                l.challenge_groupOption('${group.name}', '${group.memberCount}'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          setState(() => _groupId = value);
                          _reload();
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: AsyncView<ChallengeOverview>(
              future: _future,
              onRetry: _reload,
              builder: (context, overview) => _ChallengeSession(
                key: ValueKey(_session),
                overview: overview,
                onRestart: _reload,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnsweredItem {
  const _AnsweredItem({
    required this.question,
    required this.answer,
    required this.selectedId,
    required this.selectedText,
  });

  final ChallengeQuestion question;
  final ChallengeAnswer answer;
  final String selectedId;
  final String selectedText;
}

class _ChallengeSession extends StatefulWidget {
  const _ChallengeSession({
    super.key,
    required this.overview,
    required this.onRestart,
  });

  final ChallengeOverview overview;
  final VoidCallback onRestart;

  @override
  State<_ChallengeSession> createState() => _ChallengeSessionState();
}

class _ChallengeSessionState extends State<_ChallengeSession> {
  int _index = 0;
  String? _selectedId;
  ChallengeAnswer? _answer;
  bool _answering = false;
  bool _finished = false;
  int _correctCount = 0;
  String? _error;
  final List<_AnsweredItem> _history = [];

  Future<void> _submit(ChallengeQuestion question, ChallengeOption option) async {
    if (_answer != null || _answering) return;
    setState(() {
      _selectedId = option.id;
      _answering = true;
      _error = null;
    });
    try {
      final answer = await context.read<ChallengeService>().answer(
            token: question.id,
            optionId: option.id,
          );
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _answering = false;
        if (answer.correct) _correctCount += 1;
        _history.add(_AnsweredItem(
          question: question,
          answer: answer,
          selectedId: option.id,
          selectedText: option.text,
        ));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _answering = false;
        _error = context.l10n.challenge_answerError('$e');
      });
    }
  }

  void _next(int total) {
    if (_index >= total - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index += 1;
      _selectedId = null;
      _answer = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final overview = widget.overview;
    if (overview.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _KnowledgeCard(knowledge: overview.knowledge),
          const SizedBox(height: 16),
          EmptyState(
            icon: Icons.quiz_outlined,
            title: l.challenge_emptyTitle,
            message: l.challenge_emptyMessage,
            action: FilledButton.icon(
              onPressed: () => context.go('/tree'),
              icon: const Icon(Icons.account_tree_outlined),
              label: Text(l.challenge_toKnowledgeTree),
            ),
          ),
        ],
      );
    }

    if (_finished) {
      return _buildResult(context);
    }

    final questions = overview.questions;
    final question = questions[_index];
    final total = questions.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _KnowledgeCard(
          knowledge: overview.knowledge,
          progressLabel: l.challenge_progress('${_index + 1}', '${total}'),
          progress: total == 0 ? 0 : _index / total,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (question.difficulty != null)
                      InfoChip(
                        icon: Icons.signal_cellular_alt,
                        label: Fmt.statusLabel(question.difficulty!),
                      ),
                    if (question.understood) ...[
                      const SizedBox(width: 8),
                      InfoChip(
                        icon: Icons.check_circle_outline,
                        label: l.challenge_understood,
                      ),
                    ],
                    const Spacer(),
                    Text(
                      l.challenge_questionCounter('${_index + 1}', '${total}'),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                for (final option in question.options)
                  _buildOption(context, question, option),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                if (_answer != null) ...[
                  const SizedBox(height: 12),
                  _FeedbackBox(question: question, answer: _answer!),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () => _next(total),
                      icon: Icon(
                        _index == total - 1
                            ? Icons.emoji_events_outlined
                            : Icons.arrow_forward,
                      ),
                      label: Text(
                        _index == total - 1
                            ? l.challenge_viewResult
                            : l.challenge_nextQuestion,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context,
    ChallengeQuestion question,
    ChallengeOption option,
  ) {
    final theme = Theme.of(context);
    final answer = _answer;
    final isCorrect = answer != null && option.id == answer.correctOptionId;
    final isSelected = option.id == _selectedId;
    final isSelectedWrong = answer != null && isSelected && !isCorrect;
    final isPending = answer == null && isSelected;

    Color? background;
    Color? border;
    if (isCorrect) {
      background = Colors.green.withValues(alpha: 0.14);
      border = Colors.green.shade700;
    } else if (isSelectedWrong) {
      background = theme.colorScheme.errorContainer;
      border = theme.colorScheme.error;
    } else if (isPending) {
      background = theme.colorScheme.primaryContainer.withValues(alpha: 0.5);
      border = theme.colorScheme.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: background ?? theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border ?? theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answer == null && !_answering
              ? () => _submit(question, option)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    option.id,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(option.text, style: theme.textTheme.bodyLarge),
                  ),
                ),
                if (isCorrect) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                ] else if (isSelectedWrong) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.cancel, color: theme.colorScheme.error),
                ] else if (isPending && _answering) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final questions = widget.overview.questions;
    final total = questions.length;
    final percent = total == 0 ? 0 : (_correctCount * 100 / total).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _KnowledgeCard(knowledge: widget.overview.knowledge),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  _correctCount == total
                      ? Icons.emoji_events
                      : Icons.school_outlined,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  l.challenge_completedTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.challenge_resultSummary('${_correctCount}', '${total}', '${percent}'),
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : _correctCount / total,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: widget.onRestart,
                      icon: const Icon(Icons.replay),
                      label: Text(l.challenge_restart),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/tree'),
                      icon: const Icon(Icons.account_tree_outlined),
                      label: Text(l.challenge_toKnowledgeTree),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < _history.length; i += 1)
          _buildHistoryCard(theme, i, _history[i], questions.length),
      ],
    );
  }

  Widget _buildHistoryCard(
    ThemeData theme,
    int index,
    _AnsweredItem item,
    int total,
  ) {
    final l = context.l10n;
    final answer = item.answer;
    final correctText = _optionText(item.question, answer.correctOptionId);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  answer.correct ? Icons.check_circle : Icons.cancel,
                  color: answer.correct
                      ? Colors.green.shade700
                      : theme.colorScheme.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.challenge_historyQuestion('${index + 1}', '${total}', '${item.question.prompt}'),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              answer.correct
                  ? l.challenge_historyCorrect('${item.selectedText}')
                  : l.challenge_historyWrong('${item.selectedText}', '${correctText}'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Text(
              answer.explanation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => context.push('/tree/${answer.nodeId}'),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(l.challenge_openNode),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _optionText(ChallengeQuestion question, String optionId) {
    for (final option in question.options) {
      if (option.id == optionId) return option.text;
    }
    return optionId;
  }
}

class _FeedbackBox extends StatelessWidget {
  const _FeedbackBox({required this.question, required this.answer});

  final ChallengeQuestion question;
  final ChallengeAnswer answer;

  String _optionText(String optionId) {
    for (final option in question.options) {
      if (option.id == optionId) return option.text;
    }
    return optionId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final correct = answer.correct;
    final color = correct ? Colors.green.shade700 : theme.colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct
            ? Colors.green.withValues(alpha: 0.12)
            : theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  correct ? l.challenge_correct : l.challenge_wrong,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 8),
            Text(
              l.challenge_correctWouldBe('${answer.correctOptionId}', '${_optionText(answer.correctOptionId)}'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(answer.explanation, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.push('/tree/${answer.nodeId}'),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l.challenge_openNodeNamed('${answer.nodeTitle}')),
            ),
          ),
        ],
      ),
    );
  }
}

class _KnowledgeCard extends StatelessWidget {
  const _KnowledgeCard({
    required this.knowledge,
    this.progressLabel,
    this.progress,
  });

  final KnowledgeLevel knowledge;
  final String? progressLabel;
  final double? progress;

  double _levelProgress() {
    if (knowledge.level == 'neu' || knowledge.level == 'basis') {
      return (knowledge.score / 6).clamp(0.0, 1.0).toDouble();
    }
    if (knowledge.level == 'fortgeschritten') {
      return ((knowledge.score - 6) / 9).clamp(0.0, 1.0).toDouble();
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final counts = knowledge.difficultyCounts;
    final unknown = counts['unbekannt'] ?? 0;
    final chips = <Widget>[
      InfoChip(
        icon: Icons.account_tree_outlined,
        label: l.challenge_visitedNodes('${knowledge.visitedCount}'),
      ),
      InfoChip(
        icon: Icons.check_circle_outline,
        label: l.challenge_understoodCount('${knowledge.understoodCount}'),
      ),
      if ((counts['basis'] ?? 0) > 0)
        InfoChip(
          icon: Icons.signal_cellular_alt,
          label: l.challenge_basisCount('${counts['basis']!}'),
        ),
      if ((counts['fortgeschritten'] ?? 0) > 0)
        InfoChip(
          icon: Icons.signal_cellular_alt_2_bar,
          label: l.challenge_advancedCount('${counts['fortgeschritten']!}'),
        ),
      if ((counts['experte'] ?? 0) > 0)
        InfoChip(
          icon: Icons.signal_cellular_alt,
          label: l.challenge_expertCount('${counts['experte']!}'),
        ),
      if (unknown > 0)
        InfoChip(
          icon: Icons.layers_outlined,
          label: l.challenge_unknownCount('${unknown}'),
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.challenge_yourKnowledge,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text(_knowledgeLabel(l, knowledge)),
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  l.challenge_points('${knowledge.score}'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (progressLabel != null) ...[
                  const Spacer(),
                  Text(progressLabel!, style: theme.textTheme.labelLarge),
                ],
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress ?? _levelProgress(),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
            const SizedBox(height: 8),
            Text(
              l.challenge_knowledgeExplanation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

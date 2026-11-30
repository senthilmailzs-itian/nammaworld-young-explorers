import 'package:material_ui/material_ui.dart';

import '../models/discovery_content.dart';
import '../models/discovery_session.dart';

class DiscoverySummaryScreen extends StatelessWidget {
  const DiscoverySummaryScreen({
    super.key,
    required this.summary,
    required this.content,
    required this.onReturnToRoom,
  });

  final DiscoverySummary summary;
  final DiscoveryTopicContent content;
  final VoidCallback onReturnToRoom;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final language = summary.language;
    final challengeResult = summary.challengeResult;
    final challengeChoice = challengeResult == null
        ? null
        : content.challengeChoices.firstWhere(
            (choice) => choice.id == challengeResult.choiceId,
          );
    final responsesByChild = [
      for (final participant in summary.participants)
        (
          nickname: participant.nickname,
          responses: summary.responses
              .where((response) => response.participantId == participant.id)
              .toList(growable: false),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Group learning summary')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 520 ? 16 : 32,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        content.summaryHeading.forLanguage(language),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        summary.endedEarly
                            ? 'This is a partial summary. The session ended '
                                  'before the group challenge was completed.'
                            : 'A summary of this local demo session. No score '
                                  'or judgement is given.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 18),
                      Card(
                        color: colors.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'What we discovered',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              Text(content.fact.forLanguage(language)),
                              const SizedBox(height: 10),
                              Text(
                                content.rotationExplanation.forLanguage(
                                  language,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                content.revolutionExplanation.forLanguage(
                                  language,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                content.solarDayExplanation.forLanguage(
                                  language,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Ideas shared (${summary.responses.length})',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (summary.responses.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No text ideas were recorded before the session '
                              'ended.',
                            ),
                          ),
                        )
                      else
                        for (final contribution in responsesByChild)
                          if (contribution.responses.isNotEmpty)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contribution.nickname,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    for (final response
                                        in contribution.responses) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        response.kind ==
                                                DiscoveryResponseKind.opening
                                            ? 'First idea: ${response.text}'
                                            : 'Peer response: ${response.text}',
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                      const SizedBox(height: 16),
                      Text(
                        'Rotation check',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      for (final answer in summary.conceptAnswers)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.lightbulb_outline),
                            title: Text(answer.nickname),
                            subtitle: Text(
                              content.conceptChoices
                                  .firstWhere(
                                    (choice) => choice.id == answer.choiceId,
                                  )
                                  .label
                                  .forLanguage(language),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        'Group challenge',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child:
                              challengeResult == null || challengeChoice == null
                              ? const Text(
                                  'The group challenge was not answered.',
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Group choice: ${challengeChoice.label.forLanguage(language)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      challengeResult.isCorrect
                                          ? content.challengeCorrectFeedback
                                                .forLanguage(language)
                                          : content.challengeGentleFeedback
                                                .forLanguage(language),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        color: colors.secondaryContainer,
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Prepared demo guide, not live AI. Text responses '
                            'stay in this running app session and are not '
                            'saved to an account or server.',
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        key: const ValueKey('return-to-room-button'),
                        onPressed: onReturnToRoom,
                        icon: const Icon(Icons.meeting_room_outlined),
                        label: const Text('Return to room'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/discovery_content.dart';
import '../models/discovery_session.dart';
import '../services/voice_recognition_factory.dart';
import '../services/discovery_session_service.dart';
import '../services/voice_recognition_service.dart';
import 'discovery_summary_screen.dart';
import 'widgets/guide_prompt_card.dart';
import 'widgets/response_entry_card.dart';

class DiscoverySessionScreen extends StatefulWidget {
  const DiscoverySessionScreen({
    super.key,
    required this.session,
    required this.sessionService,
    this.voiceRecognitionService,
  });

  final DiscoverySession session;
  final DiscoverySessionService sessionService;
  final VoiceRecognitionService? voiceRecognitionService;

  @override
  State<DiscoverySessionScreen> createState() => _DiscoverySessionScreenState();
}

class _DiscoverySessionScreenState extends State<DiscoverySessionScreen> {
  final _responseController = TextEditingController();
  late DiscoverySession _session = widget.session;
  late final VoiceRecognitionService _voiceService =
      widget.voiceRecognitionService ?? createVoiceRecognitionService();
  late final bool _ownsVoiceService = widget.voiceRecognitionService == null;
  String? _errorMessage;
  bool _isEnding = false;

  @override
  void dispose() {
    _voiceService.cancel();
    if (_ownsVoiceService) {
      _voiceService.dispose();
    }
    _responseController.dispose();
    super.dispose();
  }

  void _advance() => _update(widget.sessionService.advance);

  void _changeLanguage(DiscoveryLanguage? language) {
    if (language == null) {
      return;
    }
    _update(
      (session) => widget.sessionService.changeLanguage(session, language),
    );
  }

  void _submitTextResponse() {
    try {
      final updated = widget.sessionService.submitTextResponse(
        _session,
        _responseController.text,
      );
      _voiceService.reset();
      setState(() {
        _session = updated;
        _errorMessage = null;
        _responseController.clear();
      });
    } on DiscoverySessionException catch (error) {
      setState(() => _errorMessage = error.message);
    }
  }

  void _submitConceptChoice(String choiceId) {
    _update(
      (session) => widget.sessionService.submitConceptChoice(session, choiceId),
    );
  }

  void _submitChallengeChoice(String choiceId) {
    _update(
      (session) =>
          widget.sessionService.submitChallengeChoice(session, choiceId),
    );
  }

  void _update(DiscoverySession Function(DiscoverySession) action) {
    try {
      setState(() {
        _session = action(_session);
        _errorMessage = null;
      });
    } on DiscoverySessionException catch (error) {
      setState(() => _errorMessage = error.message);
    }
  }

  Future<void> _togglePause() async {
    if (_session.isPaused) {
      _update(widget.sessionService.resume);
      return;
    }
    _update(widget.sessionService.pause);
  }

  Future<void> _confirmEnd() async {
    if (_isEnding || _session.stage == DiscoveryStage.summary) {
      return;
    }
    setState(() => _isEnding = true);
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End this discovery?'),
        content: const Text(
          'You can still see a partial learning summary. Your typed ideas '
          'will only remain in this app session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep exploring'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('End and see summary'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _isEnding = false);
    if (shouldEnd == true) {
      _update(widget.sessionService.endEarly);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_session.stage == DiscoveryStage.summary) {
      return DiscoverySummaryScreen(
        summary: widget.sessionService.buildSummary(_session),
        content: widget.sessionService.contentFor(_session),
        onReturnToRoom: () => Navigator.of(context).pop(),
      );
    }
    if (_session.isPaused) {
      return _buildPausedScreen(context);
    }

    final content = widget.sessionService.contentFor(_session);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Venus discovery'),
        leading: IconButton(
          tooltip: 'End discovery',
          onPressed: _confirmEnd,
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Session controls',
            onSelected: (action) {
              if (action == 'pause') {
                _togglePause();
              } else {
                _confirmEnd();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'pause', child: Text('Pause discovery')),
              PopupMenuItem(value: 'end', child: Text('End discovery')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 520 ? 16 : 32,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDemoNotice(context),
                      const SizedBox(height: 14),
                      _buildCurrentStep(context, content),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 10),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildCurrentStep(
    BuildContext context,
    DiscoveryTopicContent content,
  ) {
    final language = _session.language;
    return switch (_session.stage) {
      DiscoveryStage.welcome => _buildWelcomeStep(content),
      DiscoveryStage.fact => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: 'A fact about Venus',
            message: content.fact.forLanguage(language),
          ),
          const SizedBox(height: 12),
          Text(
            'Fact reference: ${content.sourceName}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          SelectableText(
            content.sourceUrl,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          _continueButton('Ask the group'),
        ],
      ),
      DiscoveryStage.openingResponses => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: 'Opening question',
            message: content.openingQuestion.forLanguage(language),
            turnLabel: _turnLabel(),
          ),
          const SizedBox(height: 12),
          ResponseEntryCard(
            controller: _responseController,
            onSubmit: _submitTextResponse,
            errorMessage: _errorMessage,
            voiceService: _voiceService,
            language: language,
          ),
        ],
      ),
      DiscoveryStage.peerResponses => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: 'Listen and respond to a friend',
            message: widget.sessionService.peerQuestionFor(_session),
            turnLabel: _turnLabel(),
            quotedIdea: _previousIdea(),
          ),
          const SizedBox(height: 12),
          ResponseEntryCard(
            controller: _responseController,
            onSubmit: _submitTextResponse,
            errorMessage: _errorMessage,
            voiceService: _voiceService,
            language: language,
          ),
        ],
      ),
      DiscoveryStage.explanation => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: content.explanationHeading.forLanguage(language),
            message: content.rotationExplanation.forLanguage(language),
          ),
          const SizedBox(height: 12),
          _explanationCard(
            context,
            'Revolution',
            content.revolutionExplanation.forLanguage(language),
          ),
          _explanationCard(
            context,
            'A Venus solar day',
            content.solarDayExplanation.forLanguage(language),
          ),
          const SizedBox(height: 12),
          _continueButton('Try a quick check'),
        ],
      ),
      DiscoveryStage.conceptCheck => _buildConceptCheck(content),
      DiscoveryStage.challenge => _buildChallenge(content),
      DiscoveryStage.summary => const SizedBox.shrink(),
    };
  }

  Widget _buildWelcomeStep(DiscoveryTopicContent content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuidePromptCard(
          title: 'Meet your Discovery Guide',
          message: content.welcome.forLanguage(_session.language),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<DiscoveryLanguage>(
          key: const ValueKey('discovery-language'),
          initialValue: _session.language,
          decoration: const InputDecoration(
            labelText: 'Guide language',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final language in DiscoveryLanguage.values)
              DropdownMenuItem(value: language, child: Text(language.label)),
          ],
          onChanged: _changeLanguage,
        ),
        const SizedBox(height: 18),
        _continueButton('Begin discovery'),
      ],
    );
  }

  Widget _buildConceptCheck(DiscoveryTopicContent content) {
    if (_session.awaitingConceptFeedback) {
      final isLastChild =
          _session.conceptAnswers.length == _session.participants.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: 'Nice thinking, ${_session.currentParticipant.nickname}!',
            message: widget.sessionService.conceptFeedbackFor(_session),
          ),
          const SizedBox(height: 14),
          _continueButton(
            isLastChild ? 'Try the group challenge' : 'Next child',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuidePromptCard(
          title: 'Quick check',
          message: content.conceptQuestion.forLanguage(_session.language),
          turnLabel: _turnLabel(),
        ),
        const SizedBox(height: 12),
        for (final choice in content.conceptChoices) ...[
          OutlinedButton(
            key: ValueKey('concept-choice-${choice.id}'),
            onPressed: () => _submitConceptChoice(choice.id),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              alignment: Alignment.centerLeft,
            ),
            child: Text(choice.label.forLanguage(_session.language)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildChallenge(DiscoveryTopicContent content) {
    final result = _session.challengeResult;
    if (result != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuidePromptCard(
            title: 'Group challenge result',
            message: widget.sessionService.challengeFeedbackFor(_session),
          ),
          const SizedBox(height: 14),
          _continueButton('See group summary'),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuidePromptCard(
          title: 'Solve it together',
          message: content.challengeQuestion.forLanguage(_session.language),
        ),
        const SizedBox(height: 12),
        for (final choice in content.challengeChoices) ...[
          OutlinedButton(
            key: ValueKey('challenge-choice-${choice.id}'),
            onPressed: () => _submitChallengeChoice(choice.id),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              alignment: Alignment.centerLeft,
            ),
            child: Text(choice.label.forLanguage(_session.language)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildPausedScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discovery paused')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause_circle_outline_rounded, size: 56),
                  const SizedBox(height: 14),
                  Text(
                    'Take your time. The discovery is paused.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('resume-discovery-button'),
                    onPressed: _togglePause,
                    child: const Text('Resume discovery'),
                  ),
                  TextButton(
                    onPressed: _confirmEnd,
                    child: const Text('End and see partial summary'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoNotice(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: Text(
          'Prepared demo guide—not live AI. Child ideas are typed locally. '
          'No microphone or speech recognition is used.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _explanationCard(
    BuildContext context,
    String title,
    String explanation,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(explanation),
          ],
        ),
      ),
    );
  }

  Widget _continueButton(String label) {
    return FilledButton(
      key: const ValueKey('continue-discovery-button'),
      onPressed: _advance,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
      child: Text(label),
    );
  }

  String _turnLabel() {
    final child = _session.currentParticipant.nickname;
    return "It's $child's turn (${_session.turnIndex + 1} of "
        '${_session.participants.length}).';
  }

  String _previousIdea() {
    final openingResponses = _session.responses
        .where((response) => response.kind == DiscoveryResponseKind.opening)
        .toList(growable: false);
    final previousIndex =
        (_session.turnIndex - 1 + openingResponses.length) %
        openingResponses.length;
    final previous = openingResponses[previousIndex];
    return '${previous.nickname} shared: “${previous.text}”';
  }
}

import '../../rooms/models/child_participant.dart';
import 'discovery_content.dart';

enum DiscoveryStage {
  welcome,
  fact,
  openingResponses,
  peerResponses,
  explanation,
  conceptCheck,
  challenge,
  summary,
}

enum DiscoveryResponseKind { opening, peer }

class DiscoveryResponse {
  const DiscoveryResponse({
    required this.participantId,
    required this.nickname,
    required this.kind,
    required this.text,
  });

  final String participantId;
  final String nickname;
  final DiscoveryResponseKind kind;
  final String text;
}

class DiscoveryChoiceResponse {
  const DiscoveryChoiceResponse({
    required this.participantId,
    required this.nickname,
    required this.choiceId,
    required this.isCorrect,
  });

  final String participantId;
  final String nickname;
  final String choiceId;
  final bool isCorrect;
}

class DiscoveryChallengeResult {
  const DiscoveryChallengeResult({
    required this.choiceId,
    required this.isCorrect,
  });

  final String choiceId;
  final bool isCorrect;
}

class DiscoverySession {
  DiscoverySession({
    required this.roomCode,
    required this.topic,
    required List<ChildParticipant> participants,
    required this.language,
    this.stage = DiscoveryStage.welcome,
    this.turnIndex = 0,
    List<DiscoveryResponse> responses = const [],
    List<DiscoveryChoiceResponse> conceptAnswers = const [],
    this.awaitingConceptFeedback = false,
    this.challengeResult,
    this.isPaused = false,
    this.endedEarly = false,
  }) : participants = List.unmodifiable(participants),
       responses = List.unmodifiable(responses),
       conceptAnswers = List.unmodifiable(conceptAnswers);

  final String roomCode;
  final String topic;
  final List<ChildParticipant> participants;
  final DiscoveryLanguage language;
  final DiscoveryStage stage;
  final int turnIndex;
  final List<DiscoveryResponse> responses;
  final List<DiscoveryChoiceResponse> conceptAnswers;
  final bool awaitingConceptFeedback;
  final DiscoveryChallengeResult? challengeResult;
  final bool isPaused;
  final bool endedEarly;

  ChildParticipant get currentParticipant => participants[turnIndex];

  DiscoverySession copyWith({
    DiscoveryLanguage? language,
    DiscoveryStage? stage,
    int? turnIndex,
    List<DiscoveryResponse>? responses,
    List<DiscoveryChoiceResponse>? conceptAnswers,
    bool? awaitingConceptFeedback,
    DiscoveryChallengeResult? challengeResult,
    bool? isPaused,
    bool? endedEarly,
  }) {
    return DiscoverySession(
      roomCode: roomCode,
      topic: topic,
      participants: participants,
      language: language ?? this.language,
      stage: stage ?? this.stage,
      turnIndex: turnIndex ?? this.turnIndex,
      responses: responses ?? this.responses,
      conceptAnswers: conceptAnswers ?? this.conceptAnswers,
      awaitingConceptFeedback:
          awaitingConceptFeedback ?? this.awaitingConceptFeedback,
      challengeResult: challengeResult ?? this.challengeResult,
      isPaused: isPaused ?? this.isPaused,
      endedEarly: endedEarly ?? this.endedEarly,
    );
  }
}

class DiscoverySummary {
  DiscoverySummary({
    required this.topic,
    required this.language,
    required List<ChildParticipant> participants,
    required List<DiscoveryResponse> responses,
    required List<DiscoveryChoiceResponse> conceptAnswers,
    required this.challengeResult,
    required this.endedEarly,
  }) : participants = List.unmodifiable(participants),
       responses = List.unmodifiable(responses),
       conceptAnswers = List.unmodifiable(conceptAnswers);

  final String topic;
  final DiscoveryLanguage language;
  final List<ChildParticipant> participants;
  final List<DiscoveryResponse> responses;
  final List<DiscoveryChoiceResponse> conceptAnswers;
  final DiscoveryChallengeResult? challengeResult;
  final bool endedEarly;
}

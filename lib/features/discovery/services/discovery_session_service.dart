import '../../rooms/models/discovery_room.dart';
import '../data/discovery_content_bank.dart';
import '../models/discovery_content.dart';
import '../models/discovery_session.dart';

enum DiscoverySessionErrorCode {
  topicComingSoon,
  roomNotReady,
  roomTooLarge,
  paused,
  invalidStage,
  emptyResponse,
  responseTooLong,
  invalidChoice,
}

class DiscoverySessionException implements Exception {
  const DiscoverySessionException(this.code);

  final DiscoverySessionErrorCode code;

  String get message => switch (code) {
    DiscoverySessionErrorCode.topicComingSoon =>
      'Only the Space discovery is ready. Animals and Amazing Science are '
          'coming soon.',
    DiscoverySessionErrorCode.roomNotReady =>
      'At least two children are needed to start a discovery.',
    DiscoverySessionErrorCode.roomTooLarge =>
      'A discovery room can have no more than three children.',
    DiscoverySessionErrorCode.paused =>
      'The discovery is paused. Resume it before continuing.',
    DiscoverySessionErrorCode.invalidStage =>
      'That step is not available right now. Please continue the discovery.',
    DiscoverySessionErrorCode.emptyResponse =>
      'Share an idea, or type “Not sure yet” to pass this turn.',
    DiscoverySessionErrorCode.responseTooLong =>
      'Please keep your idea to 280 characters or fewer.',
    DiscoverySessionErrorCode.invalidChoice =>
      'Choose one of the displayed answers to continue.',
  };
}

class DiscoverySessionService {
  const DiscoverySessionService() : _contentBank = const DiscoveryContentBank();

  final DiscoveryContentBank _contentBank;

  DiscoverySession startSession({
    required DiscoveryRoom room,
    required DiscoveryLanguage language,
  }) {
    if (_contentBank.forTopic(room.topic) == null) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.topicComingSoon,
      );
    }
    if (room.childCount < DiscoveryRoom.minimumChildren) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.roomNotReady,
      );
    }
    if (room.childCount > DiscoveryRoom.maximumChildren) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.roomTooLarge,
      );
    }

    return DiscoverySession(
      roomCode: room.code,
      topic: room.topic,
      participants: room.children,
      language: language,
    );
  }

  DiscoveryTopicContent contentFor(DiscoverySession session) {
    final content = _contentBank.forTopic(session.topic);
    if (content == null) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.topicComingSoon,
      );
    }
    return content;
  }

  DiscoverySession changeLanguage(
    DiscoverySession session,
    DiscoveryLanguage language,
  ) {
    if (session.stage != DiscoveryStage.welcome || session.isPaused) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return session.copyWith(language: language);
  }

  DiscoverySession advance(DiscoverySession session) {
    _ensureActive(session);
    return switch (session.stage) {
      DiscoveryStage.welcome => session.copyWith(stage: DiscoveryStage.fact),
      DiscoveryStage.fact => session.copyWith(
        stage: DiscoveryStage.openingResponses,
      ),
      DiscoveryStage.explanation => session.copyWith(
        stage: DiscoveryStage.conceptCheck,
      ),
      DiscoveryStage.conceptCheck => _advanceConceptCheck(session),
      DiscoveryStage.challenge => _advanceChallenge(session),
      DiscoveryStage.openingResponses ||
      DiscoveryStage.peerResponses ||
      DiscoveryStage.summary => throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      ),
    };
  }

  DiscoverySession submitTextResponse(
    DiscoverySession session,
    String response,
  ) {
    _ensureActive(session);
    if (session.stage != DiscoveryStage.openingResponses &&
        session.stage != DiscoveryStage.peerResponses) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }

    final text = response.trim();
    if (text.isEmpty) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.emptyResponse,
      );
    }
    if (text.runes.length > 280) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.responseTooLong,
      );
    }

    final kind = session.stage == DiscoveryStage.openingResponses
        ? DiscoveryResponseKind.opening
        : DiscoveryResponseKind.peer;
    final participant = session.currentParticipant;
    final responses = [
      ...session.responses,
      DiscoveryResponse(
        participantId: participant.id,
        nickname: participant.nickname,
        kind: kind,
        text: text,
      ),
    ];
    final responseCount = responses.where((item) => item.kind == kind).length;

    if (responseCount < session.participants.length) {
      return session.copyWith(responses: responses, turnIndex: responseCount);
    }
    if (kind == DiscoveryResponseKind.opening) {
      return session.copyWith(
        responses: responses,
        stage: DiscoveryStage.peerResponses,
        turnIndex: 0,
      );
    }
    return session.copyWith(
      responses: responses,
      stage: DiscoveryStage.explanation,
      turnIndex: 0,
    );
  }

  String peerQuestionFor(DiscoverySession session) {
    if (session.stage != DiscoveryStage.peerResponses) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    final openingResponses = session.responses
        .where((response) => response.kind == DiscoveryResponseKind.opening)
        .toList(growable: false);
    final previousIndex =
        (session.turnIndex - 1 + session.participants.length) %
        session.participants.length;
    final previousNickname = openingResponses[previousIndex].nickname;
    return contentFor(session).peerQuestion
        .forLanguage(session.language)
        .replaceAll('{nickname}', previousNickname);
  }

  DiscoverySession submitConceptChoice(
    DiscoverySession session,
    String choiceId,
  ) {
    _ensureActive(session);
    if (session.stage != DiscoveryStage.conceptCheck ||
        session.awaitingConceptFeedback) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    final choice = _findChoice(contentFor(session).conceptChoices, choiceId);
    final participant = session.currentParticipant;
    final answers = [
      ...session.conceptAnswers,
      DiscoveryChoiceResponse(
        participantId: participant.id,
        nickname: participant.nickname,
        choiceId: choice.id,
        isCorrect: choice.isCorrect,
      ),
    ];
    return session.copyWith(
      conceptAnswers: answers,
      awaitingConceptFeedback: true,
    );
  }

  String conceptFeedbackFor(DiscoverySession session) {
    if (session.conceptAnswers.isEmpty || !session.awaitingConceptFeedback) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    final content = contentFor(session);
    final feedback = session.conceptAnswers.last.isCorrect
        ? content.conceptCorrectFeedback
        : content.conceptGentleFeedback;
    return feedback.forLanguage(session.language);
  }

  DiscoverySession submitChallengeChoice(
    DiscoverySession session,
    String choiceId,
  ) {
    _ensureActive(session);
    if (session.stage != DiscoveryStage.challenge ||
        session.challengeResult != null) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    final choice = _findChoice(contentFor(session).challengeChoices, choiceId);
    return session.copyWith(
      challengeResult: DiscoveryChallengeResult(
        choiceId: choice.id,
        isCorrect: choice.isCorrect,
      ),
    );
  }

  String challengeFeedbackFor(DiscoverySession session) {
    final result = session.challengeResult;
    if (session.stage != DiscoveryStage.challenge || result == null) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    final content = contentFor(session);
    final feedback = result.isCorrect
        ? content.challengeCorrectFeedback
        : content.challengeGentleFeedback;
    return feedback.forLanguage(session.language);
  }

  DiscoverySession pause(DiscoverySession session) {
    if (session.stage == DiscoveryStage.summary || session.isPaused) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return session.copyWith(isPaused: true);
  }

  DiscoverySession resume(DiscoverySession session) {
    if (!session.isPaused || session.stage == DiscoveryStage.summary) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return session.copyWith(isPaused: false);
  }

  DiscoverySession endEarly(DiscoverySession session) {
    if (session.stage == DiscoveryStage.summary) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return session.copyWith(stage: DiscoveryStage.summary, endedEarly: true);
  }

  DiscoverySummary buildSummary(DiscoverySession session) {
    if (session.stage != DiscoveryStage.summary) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return DiscoverySummary(
      topic: session.topic,
      language: session.language,
      participants: session.participants,
      responses: session.responses,
      conceptAnswers: session.conceptAnswers,
      challengeResult: session.challengeResult,
      endedEarly: session.endedEarly,
    );
  }

  DiscoverySession _advanceConceptCheck(DiscoverySession session) {
    if (!session.awaitingConceptFeedback) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }

    if (session.conceptAnswers.length < session.participants.length) {
      return session.copyWith(
        turnIndex: session.conceptAnswers.length,
        awaitingConceptFeedback: false,
      );
    }
    return session.copyWith(
      stage: DiscoveryStage.challenge,
      turnIndex: 0,
      awaitingConceptFeedback: false,
    );
  }

  DiscoverySession _advanceChallenge(DiscoverySession session) {
    if (session.challengeResult == null) {
      throw const DiscoverySessionException(
        DiscoverySessionErrorCode.invalidStage,
      );
    }
    return session.copyWith(stage: DiscoveryStage.summary);
  }

  DiscoveryChoice _findChoice(List<DiscoveryChoice> choices, String id) {
    for (final choice in choices) {
      if (choice.id == id) {
        return choice;
      }
    }
    throw const DiscoverySessionException(
      DiscoverySessionErrorCode.invalidChoice,
    );
  }

  void _ensureActive(DiscoverySession session) {
    if (session.isPaused) {
      throw const DiscoverySessionException(DiscoverySessionErrorCode.paused);
    }
  }
}

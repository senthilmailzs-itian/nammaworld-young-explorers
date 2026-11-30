import 'package:flutter_test/flutter_test.dart';
import 'package:nammaworld_young_explorers/features/discovery/models/discovery_content.dart';
import 'package:nammaworld_young_explorers/features/discovery/models/discovery_session.dart';
import 'package:nammaworld_young_explorers/features/discovery/services/discovery_session_service.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/child_participant.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/discovery_room.dart';

void main() {
  const service = DiscoverySessionService();

  test('starts only Space sessions with two or three children', () {
    expect(
      () => service.startSession(
        room: _room(children: 1),
        language: DiscoveryLanguage.english,
      ),
      throwsA(
        isA<DiscoverySessionException>().having(
          (error) => error.code,
          'code',
          DiscoverySessionErrorCode.roomNotReady,
        ),
      ),
    );
    expect(
      () => service.startSession(
        room: _room(children: 4),
        language: DiscoveryLanguage.english,
      ),
      throwsA(
        isA<DiscoverySessionException>().having(
          (error) => error.code,
          'code',
          DiscoverySessionErrorCode.roomTooLarge,
        ),
      ),
    );
    expect(
      () => service.startSession(
        room: _room(children: 2, topic: 'Animals'),
        language: DiscoveryLanguage.english,
      ),
      throwsA(
        isA<DiscoverySessionException>().having(
          (error) => error.code,
          'code',
          DiscoverySessionErrorCode.topicComingSoon,
        ),
      ),
    );
  });

  test('starts a discovery session with exactly three children', () {
    final session = service.startSession(
      room: _room(children: 3),
      language: DiscoveryLanguage.english,
    );

    expect(session.participants, hasLength(3));
    expect(
      session.participants.map((participant) => participant.nickname),
      orderedEquals(['Kavi', 'Mina', 'Ravi']),
    );
    expect(session.currentParticipant, session.participants.first);
  });

  test('offers the verified Venus facts in all prepared languages', () {
    final session = service.startSession(
      room: _room(children: 2),
      language: DiscoveryLanguage.english,
    );
    final content = service.contentFor(session);

    expect(content.topic, 'Space');
    expect(content.sourceName, contains('NASA'));
    expect(content.fact.english, contains('243 Earth days'));
    expect(content.fact.english, contains('225 Earth days'));
    expect(content.solarDayExplanation.english, contains('117 Earth days'));
    expect(content.solarDayExplanation.english, contains('one noon to the next'));
    expect(content.challengeQuestion.english, contains('243 days'));
    expect(content.challengeQuestion.english, contains('225 days'));
    for (final language in DiscoveryLanguage.values) {
      expect(content.welcome.forLanguage(language), isNotEmpty);
      expect(content.openingQuestion.forLanguage(language), isNotEmpty);
      expect(content.rotationExplanation.forLanguage(language), isNotEmpty);
    }
    expect(content.solarDayExplanation.english, isNot(contains('sunrise-to-sunrise')));
  });

  test('round-robins opening and peer responses then summarizes actual input', () {
    var session = _start(service);

    session = service.advance(session);
    expect(session.stage, DiscoveryStage.fact);
    session = service.advance(session);
    expect(session.stage, DiscoveryStage.openingResponses);
    expect(session.currentParticipant.nickname, 'Kavi');

    session = service.submitTextResponse(session, 'Maybe Venus spins slowly.');
    expect(session.currentParticipant.nickname, 'Mina');
    session = service.submitTextResponse(session, 'Perhaps the orbit is quick.');
    expect(session.stage, DiscoveryStage.peerResponses);
    expect(session.currentParticipant.nickname, 'Kavi');
    expect(service.peerQuestionFor(session), contains('Mina'));

    session = service.submitTextResponse(session, 'I agree with Mina.');
    expect(session.currentParticipant.nickname, 'Mina');
    expect(service.peerQuestionFor(session), contains('Kavi'));
    session = service.submitTextResponse(session, 'Kavi made me think.');
    expect(session.stage, DiscoveryStage.explanation);

    session = service.advance(session);
    expect(session.stage, DiscoveryStage.conceptCheck);
    session = service.submitConceptChoice(session, 'orbit');
    expect(service.conceptFeedbackFor(session), contains('easy to mix up'));
    session = service.advance(session);
    expect(session.currentParticipant.nickname, 'Mina');
    session = service.submitConceptChoice(session, 'spin');
    expect(service.conceptFeedbackFor(session), contains('Rotation'));
    session = service.advance(session);
    expect(session.stage, DiscoveryStage.challenge);

    session = service.submitChallengeChoice(session, 'orbit');
    expect(service.challengeFeedbackFor(session), contains('Good try'));
    session = service.advance(session);
    expect(session.stage, DiscoveryStage.summary);

    final summary = service.buildSummary(session);
    expect(summary.responses, hasLength(4));
    expect(summary.responses.first.text, 'Maybe Venus spins slowly.');
    expect(summary.responses.last.text, 'Kavi made me think.');
    expect(summary.conceptAnswers, hasLength(2));
    expect(summary.challengeResult?.choiceId, 'orbit');
    expect(summary.challengeResult?.isCorrect, isFalse);
    expect(summary.endedEarly, isFalse);
  });

  test('prevents empty and overlong ideas and pauses responses', () {
    var session = _start(service);
    session = service.advance(session);
    session = service.advance(session);

    expect(
      () => service.submitTextResponse(session, '   '),
      throwsA(
        isA<DiscoverySessionException>().having(
          (error) => error.code,
          'code',
          DiscoverySessionErrorCode.emptyResponse,
        ),
      ),
    );
    expect(
      () => service.submitTextResponse(session, List.filled(281, 'x').join()),
      throwsA(isA<DiscoverySessionException>()),
    );

    session = service.pause(session);
    expect(
      () => service.submitTextResponse(session, 'An idea'),
      throwsA(
        isA<DiscoverySessionException>().having(
          (error) => error.code,
          'code',
          DiscoverySessionErrorCode.paused,
        ),
      ),
    );
    session = service.resume(session);
    expect(session.isPaused, isFalse);
  });

  test('ending early produces a partial summary with actual responses', () {
    var session = _start(service);
    session = service.advance(session);
    session = service.advance(session);
    session = service.submitTextResponse(session, 'Venus is interesting.');
    session = service.endEarly(session);

    final summary = service.buildSummary(session);
    expect(summary.endedEarly, isTrue);
    expect(summary.responses.single.text, 'Venus is interesting.');
    expect(summary.challengeResult, isNull);
  });
}

DiscoverySession _start(
  DiscoverySessionService service, {
  DiscoveryLanguage language = DiscoveryLanguage.english,
}) {
  return service.startSession(
    room: _room(children: 2),
    language: language,
  );
}

DiscoveryRoom _room({required int children, String topic = 'Space'}) {
  return DiscoveryRoom(
    code: 'ABC234',
    topic: topic,
    children: [
      for (var index = 0; index < children; index++)
        ChildParticipant(
          id: 'child-$index',
          nickname: switch (index) {
            0 => 'Kavi',
            1 => 'Mina',
            2 => 'Ravi',
            _ => 'Child ${index + 1}',
          },
        ),
    ],
  );
}

import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/app/nammaworld_app.dart';
import 'package:nammaworld_young_explorers/features/rooms/data/local_room_service.dart';
import 'package:nammaworld_young_explorers/features/rooms/data/room_code_generator.dart';
import 'package:nammaworld_young_explorers/features/rooms/services/room_service.dart';

void main() {
  testWidgets('Create requires a topic and creates a waiting room', (
    tester,
  ) async {
    final service = _roomService();
    await tester.pumpWidget(NammaWorldApp(roomService: service));

    await tester.tap(find.byKey(const ValueKey('create-room-button')));
    await tester.pumpAndSettle();
    expect(find.text('Pick a topic before creating a room.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await _selectTopic(tester, 'topic-space');
    await _openCreateForm(tester);
    expect(find.text('Topic: Space'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('create-nickname-field')),
      '  Mina  ',
    );
    await tester.tap(find.byKey(const ValueKey('submit-create-room')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('room-code')), findsOneWidget);
    expect(find.text('ABC234'), findsOneWidget);
    expect(find.text('Space'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Mina'), findsOneWidget);
    expect(find.text('Waiting for one more child to join.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('start-discovery-button')),
          )
          .onPressed,
      isNull,
    );
    expect(find.textContaining('not shared across devices'), findsOneWidget);
  });

  testWidgets('Join shares the created room data and topic', (tester) async {
    final service = _roomService();
    await _createRoomInUi(tester, service, topicKey: 'topic-space');
    expect(find.text('ABC234'), findsOneWidget);

    await _returnToWelcome(tester);
    await _openJoinForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('join-room-code-field')),
      'abc-234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('join-nickname-field')),
      'Mina',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();

    expect(find.text('Space'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Kavi'), findsOneWidget);
    expect(find.text('Mina'), findsOneWidget);
    expect(find.textContaining('not shared across devices'), findsOneWidget);
  });

  testWidgets('a ready Space room opens the prepared Venus discovery', (
    tester,
  ) async {
    final service = _roomService();
    await _createRoomInUi(tester, service, topicKey: 'topic-space');
    await _returnToWelcome(tester);
    await _openJoinForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('join-room-code-field')),
      'ABC234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('join-nickname-field')),
      'Mina',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();

    final startButton = find.byKey(const ValueKey('start-discovery-button'));
    expect(tester.widget<FilledButton>(startButton).onPressed, isNotNull);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(find.text('Meet your Discovery Guide'), findsOneWidget);
    expect(find.textContaining('not live AI'), findsWidgets);
    expect(
      find.textContaining('No microphone or speech recognition'),
      findsOneWidget,
    );
  });

  testWidgets('Join displays friendly invalid and missing room errors', (
    tester,
  ) async {
    await tester.pumpWidget(NammaWorldApp(roomService: _roomService()));
    await _openJoinForm(tester);

    await tester.enterText(
      find.byKey(const ValueKey('join-room-code-field')),
      'BAD!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('join-nickname-field')),
      'Mina',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();
    expect(find.textContaining('six-character room code'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('join-room-code-field')),
      'XYZ789',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not find that room'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Join displays friendly duplicate and full-room errors', (
    tester,
  ) async {
    final service = _roomService();
    final room = service.createRoom(
      topic: 'Space',
      nickname: 'Kavi',
      participantId: service.newParticipantRequestId(),
    );
    service.joinRoom(
      roomCode: room.code,
      nickname: 'Mina',
      participantId: service.newParticipantRequestId(),
    );
    service.joinRoom(
      roomCode: room.code,
      nickname: 'Ravi',
      participantId: service.newParticipantRequestId(),
    );

    await tester.pumpWidget(NammaWorldApp(roomService: service));
    await _openJoinForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('join-room-code-field')),
      room.code,
    );
    await tester.enterText(
      find.byKey(const ValueKey('join-nickname-field')),
      'Kavi',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('nickname is already in this room'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('join-nickname-field')),
      'Tara',
    );
    await tester.tap(find.byKey(const ValueKey('submit-join-room')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('already has three children and is full'),
      findsOneWidget,
    );
  });

  testWidgets('back and leave actions return safely to welcome', (
    tester,
  ) async {
    final service = _roomService();
    await tester.pumpWidget(NammaWorldApp(roomService: service));

    await _openJoinForm(tester);
    await tester.tap(find.byKey(const ValueKey('room-form-back')));
    await tester.pumpAndSettle();
    expect(find.text('Little Voices. Big Discoveries.'), findsOneWidget);

    await _selectTopic(tester, 'topic-space');
    await _createRoomInUi(
      tester,
      service,
      topicKey: 'topic-space',
      alreadySelected: true,
    );
    final roomCode = service.getRoom(roomCode: 'ABC234').code;

    final leaveButton = find.byKey(const ValueKey('leave-room-button'));
    await tester.ensureVisible(leaveButton);
    await tester.tap(leaveButton);
    await tester.pumpAndSettle();

    expect(find.text('Little Voices. Big Discoveries.'), findsOneWidget);
    expect(
      () => service.getRoom(roomCode: roomCode),
      throwsA(
        isA<RoomServiceException>().having(
          (error) => error.code,
          'code',
          RoomErrorCode.roomNotFound,
        ),
      ),
    );
  });

  testWidgets('room forms and waiting screen fit desktop and mobile widths', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(1280, 900), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      final service = _roomService();
      await tester.pumpWidget(
        NammaWorldApp(key: ValueKey(size), roomService: service),
      );
      await _selectTopic(tester, 'topic-space');
      await _createRoomInUi(
        tester,
        service,
        topicKey: 'topic-space',
        alreadySelected: true,
      );
      expect(tester.takeException(), isNull);

      await _returnToWelcome(tester);
      await _openJoinForm(tester);
      expect(tester.takeException(), isNull);
    }
  });
}

Future<void> _createRoomInUi(
  WidgetTester tester,
  LocalRoomService service, {
  required String topicKey,
  bool alreadySelected = false,
}) async {
  if (!alreadySelected) {
    await tester.pumpWidget(NammaWorldApp(roomService: service));
    await _selectTopic(tester, topicKey);
  }
  await _openCreateForm(tester);
  await tester.enterText(
    find.byKey(const ValueKey('create-nickname-field')),
    'Kavi',
  );
  await tester.tap(find.byKey(const ValueKey('submit-create-room')));
  await tester.pumpAndSettle();
}

Future<void> _selectTopic(WidgetTester tester, String topicKey) async {
  final topicCard = find.byKey(ValueKey(topicKey));
  await tester.ensureVisible(topicCard);
  await tester.tap(topicCard);
  await tester.pumpAndSettle();
}

Future<void> _openCreateForm(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('create-room-button'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _openJoinForm(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('join-room-button'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _returnToWelcome(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Back to welcome and keep this room open'));
  await tester.pumpAndSettle();
}

LocalRoomService _roomService() {
  return LocalRoomService(codeGenerator: _FixedRoomCodeGenerator());
}

class _FixedRoomCodeGenerator implements RoomCodeGenerator {
  final Queue<String> _codes = Queue<String>.from([
    'ABC234',
    'XYZ789',
    'KLM567',
  ]);

  @override
  String generate() => _codes.isEmpty ? 'QRS678' : _codes.removeFirst();
}

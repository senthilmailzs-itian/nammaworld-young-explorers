import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:nammaworld_young_explorers/features/rooms/data/local_room_service.dart';
import 'package:nammaworld_young_explorers/features/rooms/data/room_code_generator.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/discovery_room.dart';
import 'package:nammaworld_young_explorers/features/rooms/services/room_service.dart';

void main() {
  group('RandomRoomCodeGenerator', () {
    test('generates six characters without ambiguous letters or digits', () {
      final generator = RandomRoomCodeGenerator();

      for (var index = 0; index < 100; index++) {
        final code = generator.generate();

        expect(code, hasLength(6));
        expect(code, matches(RegExp(r'^[A-HJ-KM-NP-Z2-9]{6}$')));
      }
    });
  });

  group('LocalRoomService', () {
    test('creates a room with its selected topic and creator', () {
      final service = _serviceWithCodes(['ABC234']);
      final participantId = service.newParticipantRequestId();

      final room = service.createRoom(
        topic: ' space ',
        nickname: '  Kavi  ',
        participantId: participantId,
      );

      expect(room.code, 'ABC234');
      expect(room.topic, 'Space');
      expect(room.children.single.nickname, 'Kavi');
      expect(room.childCount, 1);
      expect(room.availableSeats, 2);
      expect(room.isReadyForFutureSession, isFalse);
    });

    test('uses the same room on repeated create submissions', () {
      final service = _serviceWithCodes(['ABC234', 'XYZ789']);
      final participantId = service.newParticipantRequestId();

      final created = service.createRoom(
        topic: 'Space',
        nickname: 'Kavi',
        participantId: participantId,
      );
      final retried = service.createRoom(
        topic: 'Space',
        nickname: 'Different draft',
        participantId: participantId,
      );

      expect(retried.code, created.code);
      expect(retried.topic, 'Space');
      expect(retried.childCount, 1);
    });

    test('retries a room-code collision before creating another room', () {
      final service = _serviceWithCodes(['ABC234', 'ABC234', 'XYZ789']);

      final firstRoom = service.createRoom(
        topic: 'Space',
        nickname: 'Kavi',
        participantId: service.newParticipantRequestId(),
      );
      final secondRoom = service.createRoom(
        topic: 'Space',
        nickname: 'Mina',
        participantId: service.newParticipantRequestId(),
      );

      expect(firstRoom.code, 'ABC234');
      expect(secondRoom.code, 'XYZ789');
    });

    test('joins a valid room and preserves the room topic', () {
      final service = _serviceWithCodes(['ABC234']);
      final created = _createRoom(service);

      final joined = service.joinRoom(
        roomCode: ' abc-234 ',
        nickname: 'Mina',
        participantId: service.newParticipantRequestId(),
      );

      expect(joined.code, created.code);
      expect(joined.topic, 'Space');
      expect(joined.childCount, 2);
      expect(joined.availableSeats, 1);
      expect(joined.isReadyForFutureSession, isTrue);
    });

    test('does not add the same join request more than once', () {
      final service = _serviceWithCodes(['ABC234']);
      _createRoom(service);
      final requestId = service.newParticipantRequestId();

      final firstResult = service.joinRoom(
        roomCode: 'ABC234',
        nickname: 'Mina',
        participantId: requestId,
      );
      final retryResult = service.joinRoom(
        roomCode: 'ABC234',
        nickname: 'Another name',
        participantId: requestId,
      );

      expect(firstResult.childCount, 2);
      expect(retryResult.childCount, 2);
      expect(retryResult.children.last.nickname, 'Mina');
    });

    test(
      'rejects invalid and nonexistent room codes with different errors',
      () {
        final service = _serviceWithCodes(['ABC234']);

        expect(
          () => service.joinRoom(
            roomCode: 'BAD!',
            nickname: 'Mina',
            participantId: service.newParticipantRequestId(),
          ),
          throwsA(
            isA<RoomServiceException>().having(
              (error) => error.code,
              'code',
              RoomErrorCode.invalidRoomCode,
            ),
          ),
        );
        expect(
          () => service.joinRoom(
            roomCode: 'XYZ789',
            nickname: 'Mina',
            participantId: service.newParticipantRequestId(),
          ),
          throwsA(
            isA<RoomServiceException>().having(
              (error) => error.code,
              'code',
              RoomErrorCode.roomNotFound,
            ),
          ),
        );
      },
    );

    test('rejects a fourth child when the room is full', () {
      final service = _serviceWithCodes(['ABC234']);
      _createRoom(service);
      _join(service, 'Mina');
      final fullRoom = _join(service, 'Ravi');

      expect(fullRoom.childCount, 3);
      expect(fullRoom.availableSeats, 0);
      expect(fullRoom.isFull, isTrue);
      expect(
        () => _join(service, 'Tara'),
        throwsA(
          isA<RoomServiceException>().having(
            (error) => error.code,
            'code',
            RoomErrorCode.roomFull,
          ),
        ),
      );
    });

    test('rejects blank, long, duplicate nicknames and invalid topics', () {
      final service = _serviceWithCodes(['ABC234']);
      _createRoom(service);

      expect(() => _join(service, '  '), throwsA(isA<RoomServiceException>()));
      expect(
        () => _join(service, 'Kavi'),
        throwsA(
          isA<RoomServiceException>().having(
            (error) => error.code,
            'code',
            RoomErrorCode.duplicateNickname,
          ),
        ),
      );
      expect(
        () => _join(service, List.filled(21, 'A').join()),
        throwsA(isA<RoomServiceException>()),
      );
      expect(
        () => service.createRoom(
          topic: 'Unknown topic',
          nickname: 'Tara',
          participantId: service.newParticipantRequestId(),
        ),
        throwsA(
          isA<RoomServiceException>().having(
            (error) => error.code,
            'code',
            RoomErrorCode.invalidTopic,
          ),
        ),
      );
      for (final plannedTopic in ['Animals', 'Amazing Science']) {
        expect(
          () => service.createRoom(
            topic: plannedTopic,
            nickname: 'Tara',
            participantId: service.newParticipantRequestId(),
          ),
          throwsA(
            isA<RoomServiceException>().having(
              (error) => error.code,
              'code',
              RoomErrorCode.invalidTopic,
            ),
          ),
        );
      }
    });

    test('leaves a room and removes it when its last child leaves', () {
      final service = _serviceWithCodes(['ABC234']);
      final room = _createRoom(service);
      final participantId = room.children.single.id;

      service.leaveRoom(roomCode: room.code, participantId: participantId);

      expect(
        () => service.getRoom(roomCode: room.code),
        throwsA(
          isA<RoomServiceException>().having(
            (error) => error.code,
            'code',
            RoomErrorCode.roomNotFound,
          ),
        ),
      );
    });
  });
}

LocalRoomService _serviceWithCodes(List<String> codes) {
  return LocalRoomService(codeGenerator: _FixedRoomCodeGenerator(codes));
}

DiscoveryRoom _createRoom(LocalRoomService service) {
  return service.createRoom(
    topic: 'Space',
    nickname: 'Kavi',
    participantId: service.newParticipantRequestId(),
  );
}

DiscoveryRoom _join(LocalRoomService service, String nickname) {
  return service.joinRoom(
    roomCode: 'ABC234',
    nickname: nickname,
    participantId: service.newParticipantRequestId(),
  );
}

class _FixedRoomCodeGenerator implements RoomCodeGenerator {
  _FixedRoomCodeGenerator(List<String> codes)
    : _codes = Queue<String>.from(codes);

  final Queue<String> _codes;

  @override
  String generate() {
    if (_codes.isEmpty) {
      return 'ZZZZZZ';
    }
    return _codes.removeFirst();
  }
}

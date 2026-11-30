import '../models/child_participant.dart';
import '../models/discovery_room.dart';
import '../services/room_service.dart';
import 'room_code_generator.dart';

class LocalRoomService implements RoomService {
  LocalRoomService({RoomCodeGenerator? codeGenerator})
    : _codeGenerator = codeGenerator ?? RandomRoomCodeGenerator();

  static const _allowedTopics = {'Space', 'Animals', 'Amazing Science'};
  static const _maximumCodeAttempts = 20;

  final RoomCodeGenerator _codeGenerator;
  final Map<String, DiscoveryRoom> _roomsByCode = {};
  final Map<String, String> _roomCodeByParticipantId = {};
  int _nextParticipantRequestId = 1;

  @override
  String newParticipantRequestId() {
    return 'local-child-${_nextParticipantRequestId++}';
  }

  @override
  DiscoveryRoom createRoom({
    required String topic,
    required String nickname,
    required String participantId,
  }) {
    final canonicalTopic = _validateTopic(topic);
    final cleanNickname = _validateNickname(nickname);
    _validateParticipantId(participantId);

    final existingCode = _roomCodeByParticipantId[participantId];
    if (existingCode != null) {
      final existingRoom = _roomsByCode[existingCode];
      if (existingRoom != null) {
        return existingRoom;
      }
    }

    final code = _generateUnusedCode();
    final child = ChildParticipant(id: participantId, nickname: cleanNickname);
    final room = DiscoveryRoom(
      code: code,
      topic: canonicalTopic,
      children: [child],
    );

    _roomsByCode[code] = room;
    _roomCodeByParticipantId[participantId] = code;
    return room;
  }

  @override
  DiscoveryRoom joinRoom({
    required String roomCode,
    required String nickname,
    required String participantId,
  }) {
    final code = _normalizeAndValidateRoomCode(roomCode);
    final room = _roomsByCode[code];
    if (room == null) {
      throw const RoomServiceException(RoomErrorCode.roomNotFound);
    }

    _validateParticipantId(participantId);
    final existingCode = _roomCodeByParticipantId[participantId];
    if (existingCode != null) {
      if (existingCode == code) {
        return room;
      }
      throw const RoomServiceException(RoomErrorCode.participantAlreadyInRoom);
    }

    final cleanNickname = _validateNickname(nickname);
    final normalizedNickname = cleanNickname.toLowerCase();
    if (room.children.any(
      (child) => child.normalizedNickname == normalizedNickname,
    )) {
      throw const RoomServiceException(RoomErrorCode.duplicateNickname);
    }
    if (room.isFull) {
      throw const RoomServiceException(RoomErrorCode.roomFull);
    }

    final updatedRoom = room.withChildren([
      ...room.children,
      ChildParticipant(id: participantId, nickname: cleanNickname),
    ]);
    _roomsByCode[code] = updatedRoom;
    _roomCodeByParticipantId[participantId] = code;
    return updatedRoom;
  }

  @override
  DiscoveryRoom getRoom({required String roomCode}) {
    final code = _normalizeAndValidateRoomCode(roomCode);
    final room = _roomsByCode[code];
    if (room == null) {
      throw const RoomServiceException(RoomErrorCode.roomNotFound);
    }
    return room;
  }

  @override
  void leaveRoom({required String roomCode, required String participantId}) {
    final code = _normalizeAndValidateRoomCode(roomCode);
    final room = _roomsByCode[code];
    if (room == null) {
      throw const RoomServiceException(RoomErrorCode.roomNotFound);
    }

    final childIndex = room.children.indexWhere(
      (child) => child.id == participantId,
    );
    if (childIndex == -1) {
      throw const RoomServiceException(RoomErrorCode.participantNotFound);
    }

    final updatedChildren = [...room.children]..removeAt(childIndex);
    _roomCodeByParticipantId.remove(participantId);
    if (updatedChildren.isEmpty) {
      _roomsByCode.remove(code);
      return;
    }
    _roomsByCode[code] = room.withChildren(updatedChildren);
  }

  String _validateTopic(String topic) {
    final cleanTopic = topic.trim();
    for (final allowedTopic in _allowedTopics) {
      if (allowedTopic.toLowerCase() == cleanTopic.toLowerCase()) {
        return allowedTopic;
      }
    }
    throw const RoomServiceException(RoomErrorCode.invalidTopic);
  }

  String _validateNickname(String nickname) {
    final cleanNickname = nickname.trim();
    if (cleanNickname.isEmpty || cleanNickname.runes.length > 20) {
      throw const RoomServiceException(RoomErrorCode.invalidNickname);
    }
    return cleanNickname;
  }

  void _validateParticipantId(String participantId) {
    if (participantId.trim().isEmpty) {
      throw const RoomServiceException(RoomErrorCode.invalidParticipantId);
    }
  }

  String _normalizeAndValidateRoomCode(String roomCode) {
    final normalizedCode = roomCode
        .trim()
        .replaceAll(RegExp(r'[\s-]'), '')
        .toUpperCase();
    if (normalizedCode.length != RandomRoomCodeGenerator.codeLength ||
        normalizedCode
            .split('')
            .any(
              (character) =>
                  !RandomRoomCodeGenerator.alphabet.contains(character),
            )) {
      throw const RoomServiceException(RoomErrorCode.invalidRoomCode);
    }
    return normalizedCode;
  }

  String _generateUnusedCode() {
    for (var attempt = 0; attempt < _maximumCodeAttempts; attempt++) {
      final code = _codeGenerator.generate().toUpperCase();
      try {
        final normalizedCode = _normalizeAndValidateRoomCode(code);
        if (!_roomsByCode.containsKey(normalizedCode)) {
          return normalizedCode;
        }
      } on RoomServiceException {
        continue;
      }
    }
    throw const RoomServiceException(RoomErrorCode.codeGenerationFailed);
  }
}

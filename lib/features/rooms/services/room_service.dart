import '../models/discovery_room.dart';

abstract interface class RoomService {
  String newParticipantRequestId();

  DiscoveryRoom createRoom({
    required String topic,
    required String nickname,
    required String participantId,
  });

  DiscoveryRoom joinRoom({
    required String roomCode,
    required String nickname,
    required String participantId,
  });

  DiscoveryRoom getRoom({required String roomCode});

  void leaveRoom({required String roomCode, required String participantId});
}

enum RoomErrorCode {
  invalidTopic,
  invalidNickname,
  invalidParticipantId,
  invalidRoomCode,
  roomNotFound,
  roomFull,
  duplicateNickname,
  participantAlreadyInRoom,
  participantNotFound,
  codeGenerationFailed,
}

class RoomServiceException implements Exception {
  const RoomServiceException(this.code);

  final RoomErrorCode code;

  String get message {
    return switch (code) {
      RoomErrorCode.invalidTopic =>
        'Space is the only room topic available right now. Other topics are '
            'coming soon.',
      RoomErrorCode.invalidNickname =>
        'Enter a temporary nickname with 1 to 20 characters.',
      RoomErrorCode.invalidParticipantId =>
        'This room request could not be verified. Please try again.',
      RoomErrorCode.invalidRoomCode =>
        'Enter a six-character room code using the shown letters and numbers.',
      RoomErrorCode.roomNotFound =>
        'We could not find that room. Check the code and try again.',
      RoomErrorCode.roomFull =>
        'This room already has three children and is full.',
      RoomErrorCode.duplicateNickname => 'That nickname is already in this room. Try a different temporary nickname.',
      RoomErrorCode.participantAlreadyInRoom => 'This child is already in another room. Leave it before joining a different room.',
      RoomErrorCode.participantNotFound =>
        'This child is no longer listed in the room.',
      RoomErrorCode.codeGenerationFailed =>
        'We could not create a room code right now. Please try again.',
    };
  }

  @override
  String toString() => 'RoomServiceException(${code.name}): $message';
}

import 'child_participant.dart';

class DiscoveryRoom {
  DiscoveryRoom({
    required this.code,
    required this.topic,
    required List<ChildParticipant> children,
  }) : children = List.unmodifiable(children);

  static const minimumChildren = 2;
  static const maximumChildren = 3;

  final String code;
  final String topic;
  final List<ChildParticipant> children;

  int get childCount => children.length;

  int get availableSeats => maximumChildren - childCount;

  bool get isReadyForFutureSession => childCount >= minimumChildren;

  bool get isFull => childCount >= maximumChildren;

  DiscoveryRoom withChildren(List<ChildParticipant> updatedChildren) {
    return DiscoveryRoom(code: code, topic: topic, children: updatedChildren);
  }
}

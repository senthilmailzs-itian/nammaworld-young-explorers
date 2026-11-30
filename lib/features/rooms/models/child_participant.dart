class ChildParticipant {
  const ChildParticipant({required this.id, required this.nickname});

  final String id;
  final String nickname;

  String get normalizedNickname => nickname.trim().toLowerCase();
}

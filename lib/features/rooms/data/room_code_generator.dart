import 'dart:math';

abstract interface class RoomCodeGenerator {
  String generate();
}

class RandomRoomCodeGenerator implements RoomCodeGenerator {
  RandomRoomCodeGenerator({Random? random})
    : _random = random ?? Random.secure();

  static const codeLength = 6;
  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  final Random _random;

  @override
  String generate() {
    return List.generate(
      codeLength,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
  }
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HighScoreStorage {
  final FlutterSecureStorage _storage;

  HighScoreStorage({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  Future<int> readHighScore() async {
    try {
      final v = await _storage.read(key: 'highScore');
      return v == null ? 0 : int.tryParse(v) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> writeHighScore(int value) async {
    try {
      await _storage.write(key: 'highScore', value: value.toString());
    } catch (e) {
      // ignore
    }
  }
}

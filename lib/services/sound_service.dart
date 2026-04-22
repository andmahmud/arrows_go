import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _bgPlayer = AudioPlayer();
  bool _soundEnabled = true;

  bool get soundEnabled => _soundEnabled;

  void toggleSound() => _soundEnabled = !_soundEnabled;

  Future<void> playCorrect() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/correct.wav'));
      await _player.setVolume(0.8);
      await _player.resume();
    } catch (_) {}
  }

  Future<void> playWrong() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/wrong.wav'));
      await _player.setVolume(0.9);
      await _player.resume();
    } catch (_) {}
  }

  Future<void> playTimeout() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/timeout.wav'));
      await _player.setVolume(0.8);
      await _player.resume();
    } catch (_) {}
  }

  Future<void> playGameOver() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/gameover.wav'));
      await _player.setVolume(1.0);
      await _player.resume();
    } catch (_) {}
  }

  Future<void> playSuccess() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/success.wav'));
      await _player.setVolume(1.0);
      await _player.resume();
    } catch (_) {}
  }

  Future<void> playCountdown() async {
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/countdown.wav'));
      await _player.setVolume(0.7);
      await _player.resume();
    } catch (_) {}
  }

  void dispose() {
    _player.dispose();
    _bgPlayer.dispose();
  }
}

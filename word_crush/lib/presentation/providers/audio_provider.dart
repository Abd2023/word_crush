import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AudioEngine {
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer1 = AudioPlayer();
  final AudioPlayer _sfxPlayer2 = AudioPlayer();
  final AudioPlayer _sfxPlayer3 = AudioPlayer();
  
  bool _isMuted = false;
  
  bool get isMuted => _isMuted;
  
  int _sfxIndex = 0;

  AudioEngine() {
    _initBGM();
  }

  Future<void> _initBGM() async {
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(0.15); // Kept quiet so SFX pop out
  }

  Future<void> startBGM() async {
    if (_isMuted) return;
    await _bgmPlayer.play(AssetSource('audio/bgm.wav'));
  }

  Future<void> stopBGM() async {
    await _bgmPlayer.stop();
  }

  void toggleAllMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      _bgmPlayer.pause();
    } else {
      _bgmPlayer.resume();
    }
  }

  void _playSFX(String path, {double volume = 0.5}) {
    if (_isMuted) return;
    
    // Simple round-robin player allocation to avoid cutting off sounds immediately
    AudioPlayer p;
    if (_sfxIndex == 0) p = _sfxPlayer1;
    else if (_sfxIndex == 1) p = _sfxPlayer2;
    else p = _sfxPlayer3;
    
    _sfxIndex = (_sfxIndex + 1) % 3;
    
    p.setVolume(volume);
    p.play(AssetSource(path));
  }

  void playSwipe() => _playSFX('audio/swipe.wav', volume: 0.3);
  void playMatch() => _playSFX('audio/match.wav', volume: 0.6);
  void playError() => _playSFX('audio/error.wav', volume: 0.4);
  void playJoker() => _playSFX('audio/joker.wav', volume: 0.7);
}

final audioProvider = Provider<AudioEngine>((ref) {
  final engine = AudioEngine();
  engine.startBGM();
  ref.onDispose(() {
    engine.stopBGM();
  });
  return engine;
});

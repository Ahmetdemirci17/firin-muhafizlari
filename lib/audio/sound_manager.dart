import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

enum SoundEffect {
  collect('assets/audio/sfx_collect.wav', 0.65),
  place('assets/audio/sfx_place.wav', 0.7),
  shoot('assets/audio/sfx_shoot.wav', 0.42),
  frost('assets/audio/sfx_frost.wav', 0.45),
  hit('assets/audio/sfx_hit.wav', 0.35),
  boom('assets/audio/sfx_boom.wav', 0.85),
  overdrive('assets/audio/sfx_overdrive.wav', 0.8),
  wave('assets/audio/sfx_wave.wav', 0.78),
  rollingPin('assets/audio/sfx_rolling_pin.wav', 0.75),
  win('assets/audio/sfx_win.wav', 0.85),
  lose('assets/audio/sfx_lose.wav', 0.85);

  const SoundEffect(this.bundlePath, this.defaultVolume);
  final String bundlePath;
  final double defaultVolume;

  String get assetSourcePath => bundlePath.replaceFirst('assets/', '');
}

/// Safe, pooled sound effects player with in-memory WAV preloading for
/// zero-latency playback across Android, iOS, and Web.
class SoundManager {
  SoundManager({
    bool muted = false,
    this.enabled = true,
  }) {
    _muted = muted;
  }

  late bool _muted;
  final bool enabled;
  final Map<SoundEffect, DateTime> _lastPlayed = {};
  final Map<SoundEffect, Uint8List> _cachedBytes = {};
  final List<AudioPlayer> _pool = [];
  int _poolIndex = 0;

  bool get isMuted => _muted;

  void setMuted(bool muted) {
    _muted = muted;
  }

  /// Preloads all bundled WAV effects into RAM at app startup.
  Future<void> preloadAll() async {
    if (!enabled) return;
    for (final effect in SoundEffect.values) {
      try {
        final data = await rootBundle.load(effect.bundlePath);
        _cachedBytes[effect] = data.buffer.asUint8List();
      } catch (_) {
        // Ignore if bundle unavailable in headless tests
      }
    }
  }

  AudioPlayer _nextPlayer() {
    if (_pool.length < 6) {
      final p = AudioPlayer();
      p.setReleaseMode(ReleaseMode.stop);
      _pool.add(p);
      return p;
    }
    _poolIndex = (_poolIndex + 1) % _pool.length;
    return _pool[_poolIndex];
  }

  Future<void> play(SoundEffect effect) async {
    if (!enabled || _muted) return;

    // Light throttling for rapid combat impacts & shots
    final now = DateTime.now();
    final minGapMs = switch (effect) {
      SoundEffect.hit || SoundEffect.shoot || SoundEffect.frost => 75,
      SoundEffect.collect => 45,
      _ => 0,
    };
    final prev = _lastPlayed[effect];
    if (minGapMs > 0 &&
        prev != null &&
        now.difference(prev).inMilliseconds < minGapMs) {
      return;
    }
    _lastPlayed[effect] = now;

    try {
      final player = _nextPlayer();
      await player.setVolume(effect.defaultVolume);
      final bytes = _cachedBytes[effect];
      if (bytes != null) {
        await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
      } else {
        await player.play(AssetSource(effect.assetSourcePath));
      }
    } catch (_) {
      // Ignore audio backend errors (e.g. browser autoplay policy or headless tests)
    }
  }

  Future<void> dispose() async {
    for (final p in _pool) {
      try {
        await p.dispose();
      } catch (_) {}
    }
    _pool.clear();
  }
}

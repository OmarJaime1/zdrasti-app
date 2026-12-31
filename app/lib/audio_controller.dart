import 'dart:async';
import 'package:flutter/foundation.dart';
import 'audio_backend.dart';
import 'audio_catalog.dart';
import 'preferences.dart';

enum Playback { stopped, loading, playing, error }

class _Request {
  _Request(this.clip, this.player);
  final ClipId clip;
  final ClipPlayer player;
  Playback state = Playback.loading;
  double? gain;
  Timer? timeout;
}

class AudioController extends ChangeNotifier {
  AudioController(this.preferences, {this.create = BundledPlayer.new}) {
    preferences.addListener(_sync);
  }
  final Preferences preferences;
  final ClipPlayer Function() create;
  final _active = <Channel, _Request>{};
  final _errors = <ClipId>{};
  bool _disposed = false;
  Playback status(ClipId clip) {
    final r = _active[clip.channel];
    if (r?.clip == clip) return r!.state;
    return _errors.contains(clip) ? Playback.error : Playback.stopped;
  }

  double level(Channel channel) {
    final p = preferences;
    return switch (channel) {
      Channel.music => p.muteMusic || !p.musicEnabled ? 0 : p.music,
      Channel.effects => p.muteEffects ? 0 : p.effects,
      Channel.speech => p.muteSpeech ? 0 : p.speech,
    };
  }

  double _gain(Channel c) =>
      c == Channel.music &&
          (_active.containsKey(Channel.speech) ||
              _active.containsKey(Channel.effects))
      ? 0
      : level(c);
  bool _owns(_Request r) => !_disposed && identical(_active[r.clip.channel], r);

  Future<void> play(ClipId clip) async {
    final channel = clip.channel;
    if (_disposed || level(channel) <= 0) return;
    if (channel == Channel.effects && _active.containsKey(Channel.speech)) {
      return;
    }
    if (channel == Channel.speech) _remove(Channel.effects);
    _remove(channel);
    _errors.removeWhere((e) => e.channel == channel);
    try {
      final r = _Request(clip, create());
      _active[channel] = r;
      _sync();
      notifyListeners();
      try {
        r.timeout = Timer(
          const Duration(seconds: 10),
          () => _end(r, failed: true),
        );
        await r.player.prepare(
          clip,
          () => _end(r),
          () => _end(r, failed: true),
        );
        if (!_owns(r)) return;
        await _volume(r);
        if (!_owns(r)) return;
        await r.player.start();
        r.timeout?.cancel();
        if (!_owns(r)) return;
        r.state = Playback.playing;
        _sync();
        notifyListeners();
      } catch (_) {
        _end(r, failed: true);
      }
    } catch (_) {
      _errors.add(clip);
      _sync();
      notifyListeners();
    }
  }

  Future<void> _volume(_Request r) async {
    final value = _gain(r.clip.channel);
    if (value == r.gain) return;
    r.gain = value;
    try {
      await r.player.volume(value);
    } catch (_) {
      _end(r, failed: true);
    }
  }

  void _end(_Request r, {bool failed = false}) {
    if (!_owns(r)) return;
    if (failed) _errors.add(r.clip);
    stop(r.clip.channel);
  }

  void _sync() {
    for (final r in _active.values.toList()) {
      if (level(r.clip.channel) <= 0) {
        stop(r.clip.channel);
      } else if (r.state == Playback.playing) {
        unawaited(_volume(r));
      }
    }
  }

  void _remove(Channel channel) {
    final request = _active.remove(channel);
    request?.timeout?.cancel();
    if (request != null) unawaited(_release(request.player));
  }

  Future<void> _release(ClipPlayer player) async {
    try {
      await player.close();
    } catch (_) {
      /* Never revive a released request. */
    }
  }

  void stop(Channel channel) {
    if (!_active.containsKey(channel)) return;
    _remove(channel);
    _sync();
    notifyListeners();
  }

  void stopAll() {
    for (final channel in Channel.values) {
      _remove(channel);
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    preferences.removeListener(_sync);
    stopAll();
    super.dispose();
  }
}

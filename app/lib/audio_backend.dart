import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'audio_catalog.dart';

abstract interface class ClipPlayer {
  Future<void> prepare(ClipId clip, VoidCallback ended, VoidCallback failed);
  Future<void> volume(double value);
  Future<void> start();
  Future<void> close();
}

/// One player per request keeps late plugin events tied to their owner.
class BundledPlayer implements ClipPlayer {
  final _player = AudioPlayer();
  bool _closed = false;
  StreamSubscription<void>? _events;
  @override
  Future<void> prepare(
    ClipId clip,
    VoidCallback ended,
    VoidCallback failed,
  ) async {
    _events = _player.onPlayerComplete.listen(
      (_) => ended(),
      onError: (Object error) => failed(),
    );
    await _player.setReleaseMode(
      clip.channel == Channel.music ? ReleaseMode.loop : ReleaseMode.stop,
    );
    if (_closed) return;
    if (kIsWeb) {
      // Read through Flutter's asset bundle. No streaming, Range or object URLs.
      final data = await rootBundle.load(clip.path);
      if (_closed) return;
      await _player.setSourceBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        mimeType: 'audio/wav',
      );
    } else {
      _player.audioCache = AudioCache(prefix: '');
      await _player.setSourceAsset(clip.path, mimeType: 'audio/wav');
    }
  }

  @override
  Future<void> volume(double value) => _player.setVolume(value);
  @override
  Future<void> start() => _player.resume();
  @override
  Future<void> close() async {
    _closed = true;
    await _events?.cancel();
    await _player.dispose();
  }
}

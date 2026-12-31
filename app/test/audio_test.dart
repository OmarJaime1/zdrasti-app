import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/audio_backend.dart';
import 'package:zdrasti_preview/audio_catalog.dart';
import 'package:zdrasti_preview/audio_controller.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/learning.dart';
import 'package:zdrasti_preview/map_graph.dart';
import 'package:zdrasti_preview/sofia.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'chapter_support.dart';
import 'shell_test.dart' show Memory;
import 'kuker_test.dart' show FakeNetwork, art, hit;

class Fake implements ClipPlayer {
  Completer<void>? gate;
  late ClipId clip;
  late VoidCallback end, fail;
  int starts = 0, closes = 0;
  double? gain;
  @override
  Future<void> prepare(
    ClipId id,
    VoidCallback ended,
    VoidCallback failed,
  ) async {
    clip = id;
    end = ended;
    fail = failed;
    await gate?.future;
  }

  @override
  Future<void> start() async {
    starts++;
  }

  @override
  Future<void> volume(double v) async {
    gain = v;
  }

  @override
  Future<void> close() async {
    closes++;
  }
}

class Rig {
  final players = <Fake>[];
  Fake create() {
    final f = Fake();
    players.add(f);
    return f;
  }

  Fake get last => players.last;
}

void main() {
  test(
    'Catalog covers exact local WAV files, linked contexts and bilingual listening exercises',
    () {
      AudioCatalog.validate(ClipId.values, byContent);
      expect(
        () => AudioCatalog.validate([...ClipId.values, ClipId.tap], byContent),
        throwsFormatException,
      );
      expect(
        () => AudioCatalog.validate(ClipId.values, {}),
        throwsFormatException,
      );
      expect(
        Directory('audio').listSync().map((f) => f.uri.pathSegments.last),
        unorderedEquals(ClipId.values.map((c) => '${c.file}.wav')),
      );
      for (final c in ClipId.values) {
        final bytes = File(c.path).readAsBytesSync();
        expect(String.fromCharCodes(bytes.take(4)), 'RIFF');
        expect(bytes.length, greaterThan(44));
        if (c.channel == Channel.speech) {
          expect(c.review, 'draft');
          final e = listeningExercise(c)..validate();
          expect(e.correct([c.id]), isTrue);
          expect(e.model('es'), meanings[c]!.$2);
        }
      }
    },
  );
  test(
    'Old snapshots preserve independent values, opt in only and reject invalid volumes',
    () async {
      final store = Memory()
        ..raw =
            '{"music":0.3,"effects":0.7,"muteMusic":true,"speech":-1,"musicEnabled":"true"}';
      final p = await Preferences.load(store);
      expect(p.musicEnabled, isFalse);
      expect(p.music, .3);
      expect(p.effects, .7);
      expect(p.muteMusic, isTrue);
      expect(p.speech, .6);
      p.update(() {
        p.musicEnabled = true;
        p.muteSpeech = true;
        p.speech = .4;
      });
      await p.saved;
      final fresh = await Preferences.load(store);
      expect(fresh.musicEnabled, isTrue);
      expect(fresh.muteSpeech, isTrue);
      expect(fresh.speech, .4);
    },
  );
  test(
    'Replacing a pending request, late completion, failure and disposal',
    () async {
      final rig = Rig();
      final gate = Completer<void>();
      final audio = AudioController(
        Preferences(Memory()),
        create: () {
          final f = rig.create();
          if (rig.players.length == 1) f.gate = gate;
          return f;
        },
      );
      final old = audio.play(ClipId.metro);
      final first = rig.last;
      expect(audio.status(ClipId.metro), Playback.loading);
      await audio.play(ClipId.right);
      gate.complete();
      await old;
      first.end();
      expect(first.starts, 0);
      expect(first.closes, 1);
      expect(audio.status(ClipId.right), Playback.playing);
      rig.last.fail();
      expect(audio.status(ClipId.right), Playback.error);
      await audio.play(ClipId.tap);
      audio.dispose();
      rig.last.end();
      expect(rig.last.closes, 1);
    },
  );
  test(
    'Speech priority and music opt-in, live gain and no restart on unmute',
    () async {
      final rig = Rig();
      final p = Preferences(Memory());
      final audio = AudioController(p, create: rig.create);
      await audio.play(ClipId.breeze);
      expect(rig.players, isEmpty);
      p.update(() => p.musicEnabled = true);
      await audio.play(ClipId.breeze);
      final music = rig.last;
      await audio.play(ClipId.tap);
      expect(music.gain, 0);
      final tap = rig.last;
      await audio.play(ClipId.water);
      expect(tap.closes, 1);
      await audio.play(ClipId.tap);
      expect(rig.players.length, 3);
      p.update(() => p.speech = .3);
      expect(rig.last.gain, .3);
      expect(music.gain, 0);
      p.update(() => p.muteSpeech = true);
      expect(music.gain, .6);
      expect(rig.last.closes, 1);
      p.update(() => p.muteSpeech = false);
      expect(audio.status(ClipId.water), Playback.stopped);
      p.update(() => p.music = 0);
      expect(music.closes, 1);
      audio.dispose();
    },
  );
  testWidgets(
    'Guided playback follows route and lifecycle, no sound in assessment',
    (t) async {
      final p = Preferences(Memory())
        ..progress = through(5).select(atlas.nodes[guardianId]!)
        ..attempt = Attempt(metro)
        ..outfit = const Outfit().equip(Variant.hat);
      final rig = Rig();
      final network = FakeNetwork();
      await t.pumpWidget(
        Zdrasti(preferences: p, network: network, createPlayer: rig.create),
      );
      await t.pumpAndSettle();
      await hit(t, find.text('Continue'));
      await t.pumpAndSettle();
      await hit(t, find.text('Listen in Bulgarian'));
      expect(rig.last.clip, ClipId.metro);
      await network.send(t, true);
      expect(art(t).cap, isTrue);
      await network.send(t, false);
      expect(art(t).outfit.head, Variant.hat);
      expect(rig.players.length, 1);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      expect(rig.last.closes, 1);
      expect(rig.players.length, 1);
      await hit(t, find.text('Listen in Bulgarian'));
      await t.pageBack();
      await t.pumpAndSettle();
      expect(rig.last.closes, 1);
      await hit(t, find.text('Start optional check'));
      expect(find.text('Listen in Bulgarian'), findsNothing);
      await hit(t, find.text('Здрасти!'));
      await hit(t, find.text('Submit answer'));
      expect(rig.players.length, 2);
      expect(p.attempt!.lesson, metro);
      expect(p.progress.done.length, 5);
    },
  );
  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Study keyboard, transcript fallback, errors and independent locales $width',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, width == 320 ? 568 : 800);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final p = Preferences(Memory())
          ..instruction = 'es'
          ..mode = ThemeMode.dark
          ..winter = true;
        final rig = Rig();
        await t.pumpWidget(Zdrasti(preferences: p, createPlayer: rig.create));
        await t.pumpAndSettle();
        await hit(
          t,
          width < 800 ? find.byTooltip('Study') : find.text('Study').first,
        );
        await hit(t, find.text('Listening demo'));
        final label = find.text('Listen in Bulgarian');
        await t.ensureVisible(label);
        Focus.of(t.element(label)).requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(rig.last.starts, 1);
        rig.last.fail();
        await t.pump();
        expect(find.textContaining('Audio unavailable'), findsOneWidget);
        expect(find.text(ClipId.metro.transcript!), findsNothing);
        await hit(t, find.text('Practice with text'));
        expect(find.text(ClipId.metro.transcript!), findsOneWidget);
        await hit(t, find.text('A la derecha'));
        expect(find.textContaining('Respuesta de ejemplo'), findsOneWidget);
        await hit(t, find.text('Next'));
        expect(find.text(ClipId.right.transcript!), findsNothing);
        p.update(() {
          p.ui = 'es';
          p.instruction = 'en';
        });
        await t.pumpAndSettle();
        await hit(t, find.text('To the right'));
        expect(find.textContaining('Correct!'), findsOneWidget);
        expect(find.text(ClipId.right.transcript!), findsOneWidget);
        expect(p.attempt, isNull);
        expect(p.rewards.xp, 0);
      },
    );
  }
  testWidgets('Profile samples and mute controls', (t) async {
    final p = Preferences(Memory());
    final rig = Rig();
    await t.pumpWidget(Zdrasti(preferences: p, createPlayer: rig.create));
    await t.pumpAndSettle();
    for (final label in [
      'Profile',
      'Enable music channel',
      'Play breeze loop',
      'Listen in Bulgarian',
      'Mute pronunciation',
    ]) {
      await hit(t, find.text(label).first);
    }
    await hit(t, find.byTooltip('Decrease · Music volume'));
    expect(rig.players.first.gain, .5);
    await hit(t, find.byTooltip('Increase · Music volume'));
    expect(rig.players.first.gain, .6);
    expect(rig.last.closes, 1);
    await hit(t, find.text('Mute music'));
    expect(rig.players.first.closes, 1);
    await hit(t, find.text('Play sound effect'));
    expect(rig.last.clip, ClipId.tap);
    await hit(t, find.text('Stop playback'));
    expect(rig.last.closes, 1);
  });
}

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/demo_pack.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/main.dart';
import 'package:zdrasti_preview/network.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'kuker_test.dart' show FakeNetwork, art;
import 'shell_test.dart' show Memory;

class Delayed extends FakeNetwork {
  final result = Completer<LinkState>();
  @override
  Future<LinkState> check() => result.future;
}

class Blocked extends Memory {
  @override
  Future<void> write(String value) async => throw StateError('blocked');
}

void main() {
  test(
    'Demo manifest requires supported schema, languages and existing lesson',
    () {
      for (final lang in ['en', 'es']) {
        expect(DemoPack.supports(DemoPack.manifest, lang), isTrue);
      }
      expect(DemoPack.supports(null, 'en'), isFalse);
      expect(DemoPack.supports(DemoPack.manifest, 'fr'), isFalse);
      for (final invalid in [
        {'schema': 0},
        {'version': 2},
        {
          'content': ['bad'],
        },
        {
          'instructions': ['es'],
        },
        {'id': 'other'},
        {'bundled': false},
      ]) {
        expect(
          DemoPack.supports({...DemoPack.manifest, ...invalid}, 'en'),
          isFalse,
        );
      }
    },
  );
  test(
    'Corrupt storage and failed saves surface warnings without losing session changes',
    () async {
      final p = await Preferences.load(Memory()..raw = '{');
      expect(p.storageError, isTrue);
      final blocked = Preferences(Blocked());
      blocked.update(() => blocked.outfit = blocked.outfit.equip(Variant.hat));
      await blocked.saved;
      expect(blocked.storageError, isTrue);
      expect(blocked.outfit.head, Variant.hat);
    },
  );
  test('Interface hints distinguish missing data from offline', () {
    expect(DeviceNetwork.classify([]), LinkState.unknown);
    expect(
      DeviceNetwork.classify([ConnectivityResult.none]),
      LinkState.offline,
    );
    expect(
      DeviceNetwork.classify([ConnectivityResult.wifi]),
      LinkState.available,
    );
  });
  testWidgets('Cold offline startup and reconnect preserve the saved hat', (
    t,
  ) async {
    final source = FakeNetwork()..initial = LinkState.offline;
    final p = Preferences(Memory())..outfit = const Outfit().equip(Variant.hat);
    await t.pumpWidget(
      Zdrasti(preferences: p, network: source, readiness: Future.value(false)),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('unconfirmed'), findsOneWidget);
    expect(art(t).pose, Pose.sleepy);
    expect(art(t).cap, isTrue);
    await source.send(t, false);
    expect(art(t).cap, isFalse);
    expect(art(t).outfit.head, Variant.hat);
    await t.pumpWidget(const SizedBox());
    expect(source.events.hasListener, isFalse);
  });
  testWidgets(
    'Events supersede stale checks and subscriptions stop on disposal',
    (t) async {
      final source = Delayed();
      final monitor = NetworkMonitor(source);
      expect(monitor.value, LinkState.unknown);
      source.events.add(LinkState.offline);
      source.result.complete(LinkState.available);
      await t.pump();
      expect(monitor.value, LinkState.offline);
      source.events.addError(StateError('unavailable'));
      expect(monitor.value, LinkState.unknown);
      monitor.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await t.pump();
      expect(monitor.value, LinkState.available);
      monitor.dispose();
      expect(source.events.hasListener, isFalse);
    },
  );
}

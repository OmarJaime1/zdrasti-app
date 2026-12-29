import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zdrasti_preview/kuker_state.dart';
import 'package:zdrasti_preview/l10n/app_localizations.dart';
import 'package:zdrasti_preview/preferences.dart';
import 'package:zdrasti_preview/rewards.dart';
import 'package:zdrasti_preview/main.dart';
import 'shell_test.dart' show Memory;
import 'kuker_test.dart' show FakeNetwork, hit, art;

void main() {
  test('Catalog ABI, free defaults and bilingual copy', () async {
    expect(Catalog.version, 1);
    expect(Catalog.valid(Variant.values), isTrue);
    expect(Catalog.valid([...Variant.values, Variant.hat]), isFalse);
    expect(Catalog.valid(Catalog.browse(slot: Slot.head)), isFalse);
    expect(
      Catalog.browse(collection: Collection.starter).map((v) => v.id),
      unorderedEquals([
        'fur.cream',
        'fur.cocoa',
        'sash.red',
        'sash.teal',
        'head.none',
        'head.hat',
      ]),
    );
    expect(Catalog.browse(collection: Collection.seasonal, slot: Slot.head), [
      Variant.winter,
    ]);
    expect(Variant.winter.fits(Slot.fur), isFalse);
    expect(Variant.winter.fits(Slot.head, revision: 0), isFalse);
    for (final slot in Slot.values) {
      final v = const Outfit().at(slot);
      expect(v.fits(slot) && v.owned(const RewardLedger()), isTrue);
    }
    for (final locale in ['en', 'es']) {
      final s = await AppLocalizations.delegate.load(Locale(locale));
      for (final v in Variant.values) {
        final (name, note) = v.copy(s);
        expect(
          [name, note, v.collection.label(s)].every((x) => x.trim().isNotEmpty),
          isTrue,
        );
        expect(v.owned(const RewardLedger()), v != Variant.sofiaGold);
      }
    }
  });
  test('Preview and forged snapshots cannot equip locked items', () {
    final p = Preferences(Memory());
    final sample = p.outfit.preview(Variant.sofiaGold);
    p.outfit = sample;
    p.equip(Variant.sofiaGold);
    expect(p.outfit.sash, Variant.red);
    expect(
      Outfit.restore({
        ...sample.toJson(),
        'head': 'head.winter',
        'fur': 42,
      }).toJson(),
      {'head': 'head.winter', 'fur': 'fur.cream', 'sash': 'sash.red'},
    );
    expect(p.rewards.xp, 0);
  });
  testWidgets(
    'Filters intersect, preview survives reconnect and is discarded on exit',
    (t) async {
      final store = Memory();
      final p = Preferences(store)..motion = Motion.on;
      final source = FakeNetwork();
      await t.pumpWidget(Zdrasti(preferences: p, network: source));
      await t.pumpAndSettle();
      await hit(t, find.text('Kuker'));
      await hit(t, find.text('Seasons'));
      await hit(t, find.text('Fur'));
      expect(find.text('No items match these filters.'), findsOneWidget);
      await hit(t, find.text('Clear filters'));
      await hit(t, find.text('Baba Marta sash'));
      expect(art(t).outfit.sash, Variant.spring);
      await hit(t, find.text('Cancel'));
      expect(art(t).outfit.sash, Variant.red);
      await hit(t, find.text('Baba Marta sash'));
      await hit(t, find.text('Apply'));
      await p.saved;
      final raw = store.raw;
      await source.send(t, true);
      await hit(t, find.text('Winter hat'));
      expect(art(t).cap, isTrue);
      expect(find.text('Headwear preview'), findsOneWidget);
      await hit(t, find.text('Fur'));
      expect(art(t).outfit.head, Variant.winter);
      await source.send(t, false);
      expect(art(t).cap, isFalse);
      expect(art(t).outfit.head, Variant.winter);
      expect(p.outfit.head, Variant.none);
      await hit(t, find.text('Adventure').first);
      expect(art(t).outfit.head, Variant.none);
      await hit(t, find.text('Kuker'));
      expect(find.text('Apply'), findsNothing);
      await p.saved;
      expect(store.raw, raw);
      final restored = await Preferences.load(store);
      expect(restored.outfit.sash, Variant.spring);
      expect(restored.outfit.head, Variant.none);
      expect(restored.rewards.xp, 0);
      await t.pumpWidget(const SizedBox());
    },
  );
}

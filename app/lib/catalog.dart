import 'rewards.dart';
import 'l10n/app_localizations.dart';

enum Slot { fur, sash, head }

enum Collection {
  starter('collection.starter'),
  sofia('collection.sofia'),
  seasonal('collection.seasons');

  const Collection(this.id);
  final String id;
  String label(AppLocalizations s) => switch (this) {
    starter => s.starterSet,
    sofia => s.explorer,
    seasonal => s.seasonSet,
  };
}

/// Each enum value is also the typed painter key. All artwork is original
/// in-app vector art. Collection membership does not grant ownership.
enum Variant {
  cream(Slot.fur, 'fur.cream', Collection.starter),
  cocoa(Slot.fur, 'fur.cocoa', Collection.starter),
  red(Slot.sash, 'sash.red', Collection.starter),
  teal(Slot.sash, 'sash.teal', Collection.starter),
  none(Slot.head, 'head.none', Collection.starter),
  hat(Slot.head, 'head.hat', Collection.starter),
  sofiaGold(
    Slot.sash,
    goldSashId,
    Collection.sofia,
    requires: Achievement.explorer,
  ),
  spring(Slot.sash, 'sash.baba_marta', Collection.seasonal),
  winter(Slot.head, 'head.winter', Collection.seasonal, rig: 1);

  const Variant(
    this.slot,
    this.id,
    this.collection, {
    this.requires,
    this.rig = 1,
  });
  final Slot slot;
  final String id;
  final Collection collection;
  final Achievement? requires;
  final int rig;

  bool fits(Slot target, {int revision = Catalog.rig}) =>
      target == slot && revision == rig;
  bool owned(RewardLedger rewards) =>
      requires == null || rewards.achievements.contains(requires);
  (String, String) copy(AppLocalizations s) => switch (this) {
    cream => (s.creamFur, s.creamNote),
    cocoa => (s.cocoaFur, s.cocoaNote),
    red => (s.redSash, s.redNote),
    teal => (s.tealSash, s.tealNote),
    none => (s.bareHead, s.noneNote),
    hat => (s.greenHat, s.forestNote),
    sofiaGold => (s.goldSash, s.goldNote),
    spring => (s.springBand, s.springNote),
    winter => (s.snowHat, s.snowNote),
  };
}

abstract final class Catalog {
  static const version = 1, rig = 1;
  static Iterable<Variant> browse({Collection? collection, Slot? slot}) =>
      Variant.values.where(
        (v) =>
            v.fits(slot ?? v.slot) &&
            (collection == null || v.collection == collection),
      );
  static bool valid(Iterable<Variant> items) {
    final ids = <String>{};
    return Collection.values.map((c) => c.id).toSet().length ==
            Collection.values.length &&
        items.every(
          (v) =>
              v.id.startsWith('${v.slot.name}.') &&
              ids.add(v.id) &&
              v.fits(v.slot),
        ) &&
        Slot.values.every(
          (slot) => items.any((v) => v.slot == slot && v.requires == null),
        );
  }
}

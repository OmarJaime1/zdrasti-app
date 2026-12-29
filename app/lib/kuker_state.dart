import 'dart:async';
import 'rewards.dart';
import 'package:flutter/foundation.dart';

enum Slot { fur, sash, head }

enum Variant {
  cream(Slot.fur, 'fur.cream'),
  cocoa(Slot.fur, 'fur.cocoa'),
  red(Slot.sash, 'sash.red'),
  teal(Slot.sash, 'sash.teal'),
  sofiaGold(Slot.sash, goldSashId),
  none(Slot.head, 'head.none'),
  hat(Slot.head, 'head.hat');

  const Variant(this.slot, this.id);
  final Slot slot;
  final String id;
}

@immutable
class Outfit {
  const Outfit() : this._(Variant.cream, Variant.red, Variant.none);
  const Outfit._(this.fur, this.sash, this.head);
  final Variant fur, sash, head;
  Variant at(Slot slot) => switch (slot) {
    Slot.fur => fur,
    Slot.sash => sash,
    Slot.head => head,
  };
  Outfit equip(Variant v, {RewardLedger rewards = const RewardLedger()}) =>
      v == Variant.sofiaGold && !rewards.ownsGold
      ? this
      : switch (v.slot) {
          Slot.fur => Outfit._(v, sash, head),
          Slot.sash => Outfit._(fur, v, head),
          Slot.head => Outfit._(fur, sash, v),
        };
  Map<String, String> toJson() => {
    for (final slot in Slot.values) slot.name: at(slot).id,
  };
  static Outfit restore(
    Object? raw, {
    RewardLedger rewards = const RewardLedger(),
  }) {
    var outfit = const Outfit();
    if (raw is Map) {
      for (final v in Variant.values) {
        if (raw[v.slot.name] == v.id) {
          outfit = outfit.equip(v, rewards: rewards);
        }
      }
    }
    return outfit;
  }
}

enum Pose { idle, wave, happy, encourage, thinking, sleepy, wake }

class KukerController extends ChangeNotifier {
  static const duration = Duration(milliseconds: 2000);
  Timer? _expiry;
  bool _offline = false;
  bool get offline => _offline;
  Pose? _reaction;
  Pose get pose => _reaction ?? (offline ? Pose.sleepy : Pose.idle);
  int _sequence = 0;
  int get sequence => _sequence;

  void setOffline(bool value) {
    if (value == offline) return;
    _offline = value;
    if (offline && _reaction == Pose.wake) {
      react(Pose.idle);
    } else if (_reaction == null && !offline) {
      react(Pose.wake);
    } else {
      notifyListeners();
    }
  }

  void react(Pose next) {
    assert(next != Pose.sleepy);
    _expiry?.cancel();
    _sequence++;
    _reaction = next == Pose.idle ? null : next;
    if (_reaction != null) {
      _expiry = Timer(duration, () => react(Pose.idle));
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    super.dispose();
  }
}

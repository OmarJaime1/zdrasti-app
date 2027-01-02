import 'plovdiv.dart';
import 'sofia_ids.dart';

const goldSashId = 'sash.sofia_gold';

enum Achievement {
  firstSteps('achievement.first_steps'),
  findingFeet('achievement.finding_feet'),
  explorer('achievement.sofia_explorer');

  const Achievement(this.id);
  final String id;
}

/// Milestone IDs are stable stop IDs. Dependencies here describe historical
/// practice only. Current lesson eligibility always belongs to the map.
class RewardRule {
  const RewardRule(this.id, this.xp, [this.requires = const {}]);
  final String id;
  final int xp;
  final Set<String> requires;
}

const _lessons = {helloId, metroId, parkId, tramId, foodId};
const sofiaRewards = [
  RewardRule(helloId, 20),
  RewardRule(metroId, 20, {helloId}),
  RewardRule(parkId, 20, {metroId}),
  RewardRule(tramId, 20, {parkId}),
  RewardRule(foodId, 20, {tramId}),
  RewardRule(guardianId, 50, _lessons),
];

const plovdivRewards = [
  RewardRule(numbersId, 20),
  RewardRule(pricesId, 20, {numbersId}),
  RewardRule(shopId, 20, {pricesId}),
  RewardRule(cafeId, 20, {shopId}),
  RewardRule(marketId, 50, {numbersId, pricesId, shopId, cafeId}),
];
const rewardRules = [...sofiaRewards, ...plovdivRewards];

class RewardLedger {
  const RewardLedger() : milestones = const {};
  RewardLedger._(Set<String> ids) : milestones = Set.unmodifiable(ids);
  final Set<String> milestones;
  static const version = 1;

  int get xp => rewardRules
      .where((r) => milestones.contains(r.id))
      .fold(0, (total, r) => total + r.xp);
  Set<Achievement> get achievements {
    final count = milestones.intersection(_lessons).length;
    return {
      if (count >= 1) Achievement.firstSteps,
      if (count >= 3) Achievement.findingFeet,
      if (count == _lessons.length && milestones.contains(guardianId))
        Achievement.explorer,
    };
  }

  bool get ownsGold => achievements.contains(Achievement.explorer);

  static Set<String> _valid(Set<String> ids) {
    final earned = <String>{};
    for (final rule in rewardRules) {
      if (ids.contains(rule.id) && earned.containsAll(rule.requires)) {
        earned.add(rule.id);
      }
    }
    return earned;
  }

  static RewardLedger restore(Object? raw) {
    if (raw case {
      'version': RewardLedger.version,
      'milestones': List entries,
    }) {
      final ids = entries
          .take(64)
          .whereType<String>()
          .where((s) => s.length <= 80)
          .toSet();
      return RewardLedger._(_valid(ids));
    }
    return const RewardLedger();
  }

  /// Validate the map separately so malformed fragments cannot complete
  /// each other's prerequisites.
  RewardLedger reconcile(Set<String> completed) {
    if (milestones.containsAll(completed)) return this;
    return RewardLedger._({...milestones, ..._valid(completed)});
  }

  RewardLedger recordFinish(
    String id, {
    required Set<String> before,
    required Set<String> after,
  }) {
    if (before.contains(id) ||
        milestones.contains(id) ||
        !after.contains(id) ||
        after.length != before.length + 1 ||
        !after.containsAll(before) ||
        !milestones.containsAll(before) ||
        !_valid(after).contains(id)) {
      return this;
    }
    return RewardLedger._({...milestones, id});
  }

  Map<String, Object> toJson() => {
    'version': version,
    'milestones': milestones.toList(),
  };
}

class RewardGain {
  RewardGain(RewardLedger before, RewardLedger after)
    : xp = after.xp - before.xp,
      achievements = after.achievements.difference(before.achievements),
      gold = after.ownsGold && !before.ownsGold;
  final int xp;
  final Set<Achievement> achievements;
  final bool gold;
}

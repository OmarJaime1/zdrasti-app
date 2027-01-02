import 'dart:convert';
import 'study_catalog.dart';
import 'revision.dart';
import 'assessment.dart';

import 'map_graph.dart';
import 'course.dart';
import 'rewards.dart';
import 'demo_pack.dart';
import 'learning.dart';
import 'kuker_state.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PreferenceStore {
  Future<String?> read();
  Future<void> write(String value);
}

class DeviceStore implements PreferenceStore {
  static const key = 'zdrasti.preferences.v1';
  @override
  Future<String?> read() => SharedPreferencesAsync().getString(key);
  @override
  Future<void> write(String value) =>
      SharedPreferencesAsync().setString(key, value);
}

enum Motion { system, on, off }

class Preferences extends ChangeNotifier {
  Preferences(this.store, {DateTime Function()? clock})
    : revision = Revision(clock: clock);
  final Revision revision;
  final PreferenceStore store;
  final study = StudyHistory();
  MapProgress progress = const MapProgress();
  Attempt? attempt;
  AssessmentAttempt? assessment;
  AssessmentResult? latest;
  bool get canAssess => course.canAssess(sofiaChapter.id, progress.done);

  void resetChapter() {
    final chapter = progress.graph.chapter;
    update(() {
      if (progress.graph.stopFor(attempt?.lesson.id) != null) attempt = null;
      if (chapter.assessment != null) {
        assessment = null;
        latest = null;
      }
      progress = progress.resetChapter();
    });
  }

  void beginAssessment() {
    if (canAssess && assessment == null) {
      update(() => assessment = AssessmentAttempt(sofiaChapter.assessment!));
    }
  }

  bool finishAssessment(AssessmentAttempt session) {
    if (!canAssess ||
        !identical(session, assessment) ||
        !identical(session.definition, sofiaChapter.assessment!)) {
      return false;
    }
    final result = session.finish();
    if (result == null) return false;
    update(() {
      assessment = null;
      latest = result;
    });
    return true;
  }

  Map? legacyDemo;
  RewardLedger _rewards = const RewardLedger();
  RewardLedger get rewards => _rewards;
  Outfit _outfit = const Outfit();
  Outfit get outfit => _outfit;
  set outfit(Outfit value) {
    if (Slot.values.any(
      (slot) => !value.at(slot).fits(slot) || !value.at(slot).owned(rewards),
    )) {
      return;
    }
    _outfit = value;
  }

  void equip(Variant item) {
    if (!item.fits(item.slot) || !item.owned(rewards)) return;
    update(() => outfit = outfit.equip(item, rewards: rewards));
  }

  /// One ordered snapshot covers completion, cleared attempt, outfit and XP.
  RewardGain? finish(Attempt session, Completion result) {
    final n = progress.graph.stopFor(result.id);
    if (n == null ||
        !identical(attempt, session) ||
        !session.recap ||
        !identical(session.lesson, result.lesson) ||
        !identical(course.lessons[n.content], result.lesson) ||
        !progress.eligible(n)) {
      return null;
    }
    final before = progress;
    final after = before.complete(result);
    final prior = _rewards.reconcile(before.done);
    final earned = prior.recordFinish(
      n.id,
      before: before.done,
      after: after.done,
    );
    update(() {
      attempt = null;
      progress = after.select(n);
      _rewards = earned;
    });
    return identical(prior, earned) ? null : RewardGain(prior, earned);
  }

  String ui = 'en', instruction = 'en';
  ThemeMode mode = ThemeMode.system;
  Motion motion = Motion.system;
  bool winter = false,
      musicEnabled = false,
      muteSpeech = false,
      muteMusic = false,
      muteEffects = false,
      storageError = false;
  double music = .6, effects = .6, speech = .6;
  Future<void> _pending = Future.value();
  Future<void> get saved => _pending;

  static Future<Preferences> load(PreferenceStore store) async {
    final p = Preferences(store);
    try {
      final raw = await store.read();
      if (raw == null) return p;
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) {
        p.storageError = true;
        return p;
      }
      double volume(Object? v) =>
          v is num && v >= 0 && v <= 1 ? v.toDouble() : .6;
      p.study.restore(data['study']);
      p.revision.restore(data['revision']);
      p.progress = MapProgress.restore(data['map']);
      final old = data['map'];
      final rawAttempt = data['attempt'];
      if (old is Map && old['version'] == 1) {
        p.legacyDemo = {'map': old, 'attempt': ?rawAttempt};
      } else {
        if (data['legacyDemo'] is Map) p.legacyDemo = data['legacyDemo'];
        if (rawAttempt is Map && DemoPack.supports(DemoPack.manifest, 'en')) {
          final n = stopFor(rawAttempt['lesson']);
          if (n != null && course.eligible(n.id, p.progress.done)) {
            p.attempt = Attempt.restore(course.lessons[n.content]!, rawAttempt);
          }
        }
      }
      if (p.canAssess) {
        p.assessment = AssessmentAttempt.restore(
          sofiaChapter.assessment!,
          data['assessment'],
        );
        p.latest = AssessmentResult.restore(
          sofiaChapter.assessment!,
          data['latestAssessment'],
        );
      }
      final historical = RewardLedger.restore(data['rewards']);
      p._rewards = historical.reconcile(p.progress.done);
      p.outfit = Outfit.restore(data['outfit'], rewards: p.rewards);
      p.ui = data['ui'] == 'es' ? 'es' : 'en';
      p.instruction = data['instruction'] == 'es' ? 'es' : 'en';
      p.mode = ThemeMode.values.firstWhere(
        (v) => v.name == data['mode'],
        orElse: () => ThemeMode.system,
      );
      p.motion = Motion.values.firstWhere(
        (v) => v.name == data['motion'],
        orElse: () => Motion.system,
      );
      p.winter = data['winter'] == true;
      p.speech = volume(data['speech']);
      p.muteSpeech = data['muteSpeech'] == true;
      p.musicEnabled = data['musicEnabled'] == true;
      p.music = volume(data['music']);
      p.effects = volume(data['effects']);
      p.muteMusic = data['muteMusic'] == true;
      p.muteEffects = data['muteEffects'] == true;
      if (p.rewards.xp > historical.xp) {
        // Persist GAME-001 backfill before any future chapter reset. No UI event.
        p._save();
      }
    } catch (_) {
      p.storageError = true;
    }
    return p;
  }

  bool reduced(bool platform) =>
      motion == Motion.system ? platform : motion == Motion.on;

  void update(void Function() change) {
    change();
    _save();
    notifyListeners();
  }

  void _save() {
    final snapshot = jsonEncode({
      'study': study.toJson(),
      'revision': revision.toJson(),
      'map': progress.toJson(),
      'rewards': rewards.toJson(),
      if (legacyDemo != null) 'legacyDemo': legacyDemo,
      if (attempt != null) 'attempt': attempt!.toJson(),
      if (assessment != null) 'assessment': assessment!.toJson(),
      if (latest != null) 'latestAssessment': latest!.toJson(),
      'outfit': outfit.toJson(),
      'ui': ui,
      'instruction': instruction,
      'mode': mode.name,
      'motion': motion.name,
      'winter': winter,
      'speech': speech,
      'muteSpeech': muteSpeech,
      'musicEnabled': musicEnabled,
      'music': music,
      'effects': effects,
      'muteMusic': muteMusic,
      'muteEffects': muteEffects,
    });
    _pending = _pending.then((_) async {
      try {
        await store.write(snapshot);
      } catch (_) {
        if (!storageError) {
          storageError = true;
          notifyListeners();
        }
      }
    });
  }
}

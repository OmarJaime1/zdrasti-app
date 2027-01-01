import 'assessment.dart';
import 'audio_catalog.dart';
import 'learning.dart';
import 'study_catalog.dart';

enum Level { a1, a2, b1, b2, c1, c2 }

typedef EvidenceLink = ({
  String lesson,
  int revision,
  String item,
  String option,
  String entry,
  int studyRevision,
});
typedef AssetLink = ({ClipId clip, int revision, int? lessonRevision});

void _require(bool ok, String message) {
  if (!ok) throw FormatException(message);
}

void _unique(Set<String> ids, String id) {
  _require(
    RegExp(r'^[a-z][a-z0-9._-]{0,79}$').hasMatch(id) && ids.add(id),
    'Invalid or duplicate ID $id',
  );
}

/// Ordered route and compiled content are paired, never joined by list index.
class Chapter {
  Chapter({
    required this.id,
    required this.packId,
    required this.title,
    required this.source,
    required List<Location> route,
    required this.guardian,
    this.revision = 1,
    this.review = 'draft',
    this.assessment,
    List<String> discoveries = const [],
    List<EvidenceLink> links = const [],
    List<AssetLink> audio = const [],
  }) : route = List.unmodifiable(route),
       discoveries = List.unmodifiable(discoveries),
       links = List.unmodifiable(links),
       audio = List.unmodifiable(audio),
       pack = DraftPack(route.map((n) => n.lesson).toList()) {
    _require(
      title.complete &&
          source.trim().isNotEmpty &&
          review == 'draft' &&
          revision == 1,
      'Unsupported pack $packId',
    );
    _require(
      route.length >= 2 && route.last.stop == guardian,
      'Invalid guardian $id',
    );
    final stops = <String>{}, objectives = <String>{};
    for (final d in discoveries) {
      _unique(stops, d);
    }
    for (final n in route) {
      _unique(stops, n.stop);
      _unique(objectives, n.lesson.objective.id);
    }
    final regular = route.take(route.length - 1).map((n) => n.lesson).toList();
    final required = route.last.lesson.requires;
    _require(
      required.length == regular.length &&
          regular.every((l) => required.contains(l.id)),
      'Incomplete guardian prerequisites $id',
    );
    final form = assessment;
    if (form != null) {
      _require(
        form.lessons.length == regular.length &&
            regular.indexed.every((p) => identical(form.lessons[p.$1], p.$2)),
        'Assessment prerequisites $id',
      );
    }
    final mapped = <(String, String)>{}, targets = <String>{};
    for (final link in links) {
      final lesson = regular.where((l) => l.id == link.lesson).firstOrNull;
      final item = lesson?.items.where((e) => e.id == link.item).firstOrNull;
      final target = entries.where((e) => e.id == link.entry).firstOrNull;
      _require(
        lesson?.revision == link.revision &&
            item != null &&
            item.kind == TaskKind.choice &&
            item.answer.single == link.option &&
            target != null &&
            target.id.split('.').last == link.option &&
            link.studyRevision == StudyCatalog.revision &&
            item.context
                    .toLowerCase()
                    .split(RegExp('[^а-яѝ]+'))
                    .where((w) => w == target.bg.toLowerCase())
                    .length ==
                1 &&
            mapped.add((link.lesson, link.item)) &&
            targets.add(link.entry),
        'Invalid evidence $link',
      );
    }
    for (final ref in audio) {
      final clip = ref.clip;
      final lesson = pack.lessons.where((l) => l.id == clip.lesson).firstOrNull;
      _require(
        ref.revision == clip.revision &&
            (clip.channel == Channel.speech
                ? lesson != null &&
                      lesson.revision == ref.lessonRevision &&
                      lesson.items.any(
                        (e) =>
                            e.id == clip.item && e.context == clip.transcript,
                      )
                : ref.lessonRevision == null),
        'Invalid audio ${clip.id}',
      );
    }
  }
  final String id, packId, guardian, source, review;
  final int revision;
  final Copy title;
  final DraftPack pack;
  final List<Location> route;
  final List<String> discoveries;
  final List<EvidenceLink> links;
  final List<AssetLink> audio;
  final Assessment? assessment;
  bool get publishable => false;
}

class World {
  World(
    this.id,
    this.level,
    List<Chapter> chapters, {
    List<String> planned = const [],
  }) : chapters = List.unmodifiable(chapters),
       planned = List.unmodifiable(planned);
  final String id;
  final Level level;
  final List<Chapter> chapters;
  final List<String> planned;
}

/// Pure Dart graph. A chapter owns its prerequisites and its terminal guardian.
class Curriculum {
  Curriculum(
    this.id,
    List<World> worlds, {
    this.schema = 1,
    this.target = 'bg',
    List<String> languages = const ['en', 'es'],
  }) : worlds = List.unmodifiable(worlds),
       languages = List.unmodifiable(languages) {
    _require(
      schema == 1 &&
          target == 'bg' &&
          languages.join(',') == 'en,es' &&
          languages.length == 2 &&
          worlds.isNotEmpty,
      'Unsupported course',
    );
    final ids = <String>{}, levels = <Level>{}, clips = <String>{};
    final chapters = <String, Chapter>{},
        lessons = <String, LessonData>{},
        stops = <String, Location>{},
        locations = <String, String>{};
    final evidence = <(String, String), EvidenceLink>{};
    _unique(ids, id);
    for (final w in worlds) {
      _unique(ids, w.id);
      _require(levels.add(w.level), 'Duplicate world level');
      for (final planned in w.planned) {
        _unique(ids, planned);
      }
      for (final c in w.chapters) {
        _unique(ids, c.id);
        _unique(ids, c.packId);
        chapters[c.id] = c;
        for (final d in c.discoveries) {
          _unique(ids, d);
        }
        for (final n in c.route) {
          final lesson = n.lesson;
          _unique(ids, n.stop);
          _unique(ids, lesson.id);
          _unique(ids, lesson.objective.id);
          stops[n.stop] = n;
          locations[lesson.id] = n.stop;
          lessons[lesson.id] = lesson;
        }
        final form = c.assessment;
        if (form != null) {
          _unique(ids, form.id);
          _unique(ids, form.form);
        }
        for (final a in c.audio) {
          _unique(clips, a.clip.id);
        }
        for (final link in c.links) {
          evidence[(link.lesson, link.item)] = link;
        }
      }
    }
    _require(chapters.isNotEmpty, 'No available chapter');
    this.chapters = Map.unmodifiable(chapters);
    this.lessons = Map.unmodifiable(lessons);
    this.stops = Map.unmodifiable(stops);
    _locations = Map.unmodifiable(locations);
    _links = Map.unmodifiable(evidence);
  }
  final String id, target;
  final int schema;
  final List<String> languages;
  final List<World> worlds;
  late final Map<String, Chapter> chapters;
  late final Map<String, LessonData> lessons;
  late final Map<String, Location> stops;
  late final Map<String, String> _locations;
  late final Map<(String, String), EvidenceLink> _links;
  String? stopFor(Object? lesson) => _locations[lesson];
  EvidenceLink? linkFor(LessonData lesson, Exercise item) =>
      identical(lessons[lesson.id], lesson) && lesson.items.contains(item)
      ? _links[(lesson.id, item.id)]
      : null;

  Iterable<String> prerequisites(String stop) =>
      stops[stop]!.lesson.requires.map((id) => _locations[id]!);
  bool eligible(String stop, Set<String> done) =>
      stops.containsKey(stop) && done.containsAll(prerequisites(stop));
  bool canAssess(String chapter, Set<String> done) =>
      chapters[chapter]?.assessment?.lessons.every(
        (l) => done.contains(_locations[l.id]),
      ) ??
      false;
  Set<String> complete(String chapter, Set<String> done, Completion result) {
    final stop = stopFor(result.id);
    if (stop == null ||
        done.contains(stop) ||
        !identical(lessons[result.id], result.lesson) ||
        !(chapters[chapter]?.route.contains(stops[stop]) ?? false) ||
        !eligible(stop, done)) {
      return done;
    }
    return Set.unmodifiable({...done, stop});
  }

  Map<String, int> encode(Set<String> done) => {
    for (final id in done) id: stops[id]!.lesson.revision,
  };
  Set<String> restore(Object? saved) {
    final valid = <String>{};
    if (saved is Map) {
      for (final n in stops.values) {
        if (saved[n.stop] == n.lesson.revision && eligible(n.stop, valid)) {
          valid.add(n.stop);
        }
      }
    }
    return Set.unmodifiable(valid);
  }
}

import 'dart:ui' show Offset;

import 'learning.dart';
import 'sofia.dart';

enum Region {
  country('bg'),
  world('bg.a1'),
  chapter('bg.a1.sofia');

  const Region(this.id);
  final String id;
}

enum StopKind { gateway, city, lesson, guardian, discovery }

enum Availability { locked, available, completed, planned }

enum CopyKey {
  a1,
  a2,
  b1,
  b2,
  c1,
  c2,
  sofia,
  plovdiv,
  varna,
  hello,
  park,
  food,
  culture,
  metro,
  tram,
  guardian,
  dog,
}

class Stop {
  const Stop(
    this.id,
    this.region,
    this.kind,
    this.copy,
    this.position, {
    this.requires = const [],
    this.planned = false,
    this.content,
    this.destination,
    this.from,
    this.bend,
  });
  final String id;
  final Region region;
  final StopKind kind;
  final CopyKey copy;
  final Offset position;
  final List<String> requires;
  final bool planned;
  final String? content, from;
  final Region? destination;
  final Offset? bend;
  bool get completable => kind == StopKind.lesson || kind == StopKind.guardian;
}

const helloId = 'sofia.neighbors',
    parkId = 'sofia.park',
    foodId = 'sofia.bakery';
const metroId = 'sofia.metro',
    tramId = 'sofia.tram',
    guardianId = 'sofia.guardian';
const stops = [
  Stop(
    'world.a1',
    Region.country,
    StopKind.gateway,
    CopyKey.a1,
    Offset(.19, .57),
    destination: Region.world,
  ),
  Stop(
    'world.a2',
    Region.country,
    StopKind.gateway,
    CopyKey.a2,
    Offset(.36, .31),
    planned: true,
  ),
  Stop(
    'world.b1',
    Region.country,
    StopKind.gateway,
    CopyKey.b1,
    Offset(.46, .69),
    planned: true,
  ),
  Stop(
    'world.b2',
    Region.country,
    StopKind.gateway,
    CopyKey.b2,
    Offset(.6, .34),
    planned: true,
  ),
  Stop(
    'world.c1',
    Region.country,
    StopKind.gateway,
    CopyKey.c1,
    Offset(.71, .64),
    planned: true,
  ),
  Stop(
    'world.c2',
    Region.country,
    StopKind.gateway,
    CopyKey.c2,
    Offset(.84, .29),
    planned: true,
  ),
  Stop(
    'chapter.sofia',
    Region.world,
    StopKind.city,
    CopyKey.sofia,
    Offset(.19, .54),
    destination: Region.chapter,
  ),
  Stop(
    'chapter.plovdiv',
    Region.world,
    StopKind.city,
    CopyKey.plovdiv,
    Offset(.5, .71),
    planned: true,
  ),
  Stop(
    'chapter.varna',
    Region.world,
    StopKind.city,
    CopyKey.varna,
    Offset(.81, .37),
    planned: true,
  ),
  Stop(
    helloId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.hello,
    Offset(.13, .36),
    content: helloContent,
  ),
  Stop(
    metroId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.metro,
    Offset(.19, .79),
    content: whereContent,
    from: helloId,
    bend: Offset(.19, .58),
    requires: [helloId],
  ),
  Stop(
    parkId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.park,
    Offset(.42, .55),
    content: parkContent,
    from: metroId,
    bend: Offset(.34, .72),
    requires: [metroId],
  ),
  Stop(
    tramId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.tram,
    Offset(.59, .83),
    content: ticketContent,
    from: parkId,
    bend: Offset(.47, .74),
    requires: [parkId],
  ),
  Stop(
    foodId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.food,
    Offset(.86, .76),
    content: foodContent,
    from: tramId,
    bend: Offset(.74, .82),
    requires: [tramId],
  ),
  Stop(
    guardianId,
    Region.chapter,
    StopKind.guardian,
    CopyKey.guardian,
    Offset(.86, .32),
    content: challengeContent,
    from: foodId,
    bend: Offset(.77, .53),
    requires: [helloId, metroId, parkId, tramId, foodId],
  ),
  Stop(
    'sofia.dog',
    Region.chapter,
    StopKind.discovery,
    CopyKey.dog,
    Offset(.38, .28),
  ),
  Stop(
    'sofia.note',
    Region.chapter,
    StopKind.discovery,
    CopyKey.culture,
    Offset(.62, .31),
  ),
];

class MapGraph {
  MapGraph(List<Stop> source)
    : nodes = Map.unmodifiable({for (final n in source) n.id: n}) {
    if (nodes.length != source.length) throw ArgumentError('Duplicate ID');
    bool valid(Offset p) => p.dx >= 0 && p.dx <= 1 && p.dy >= 0 && p.dy <= 1;
    final visiting = <String>{}, checked = <String>{};
    void visit(Stop n) {
      if (checked.contains(n.id)) return;
      if (!visiting.add(n.id)) throw ArgumentError('Prerequisite cycle');
      if (n.id.isEmpty ||
          !valid(n.position) ||
          (n.bend != null && !valid(n.bend!)) ||
          (n.completable != (n.content != null)) ||
          (n.content != null && !byContent.containsKey(n.content)) ||
          (n.destination != null &&
              !source.any((other) => other.region == n.destination)) ||
          (n.from != null &&
              (!n.requires.contains(n.from) ||
                  nodes[n.from]?.region != n.region))) {
        throw ArgumentError('Invalid node ${n.id}');
      }
      for (final id in n.requires) {
        final dep = nodes[id];
        if (dep == null || !dep.completable || dep.planned) {
          throw ArgumentError('Invalid prerequisite $id');
        }
        visit(dep);
      }
      visiting.remove(n.id);
      checked.add(n.id);
    }

    for (final n in source) {
      visit(n);
    }
  }
  final Map<String, Stop> nodes;
  Iterable<Stop> inRegion(Region region) =>
      nodes.values.where((n) => n.region == region);
}

final atlas = MapGraph(stops);

final route = List<Stop>.unmodifiable(
  atlas.inRegion(Region.chapter).where((n) => n.completable),
);
Stop? stopFor(Object? content) =>
    route.where((n) => n.content == content).firstOrNull;

class MapProgress {
  const MapProgress._(this.region, this.selected, this.done);
  const MapProgress() : this._(Region.country, 'world.a1', const {});
  final Region region;
  final String selected;
  final Set<String> done;
  Stop get current => atlas.nodes[selected]!;
  bool get finished => done.contains(guardianId);
  int get count => done.where((id) => id != guardianId).length;
  Stop get next =>
      route.firstWhere((n) => !done.contains(n.id), orElse: () => route.first);
  Availability status(Stop n) {
    if (n.planned) return Availability.planned;
    if (!done.containsAll(n.requires)) return Availability.locked;
    return done.contains(n.id)
        ? Availability.completed
        : Availability.available;
  }

  bool eligible(Stop n) =>
      status(n) == Availability.available ||
      status(n) == Availability.completed;
  MapProgress select(Stop n) => MapProgress._(n.region, n.id, done);
  MapProgress go(Region target) => select(
    target == Region.chapter
        ? next
        : atlas.inRegion(target).firstWhere(eligible),
  );
  MapProgress complete(Completion result) {
    final n = stopFor(result.id);
    if (n == null ||
        !identical(byContent[n.content], result.lesson) ||
        !eligible(n)) {
      return this;
    }
    return _record(n);
  }

  MapProgress _record(Stop n) => status(n) == Availability.available
      ? MapProgress._(region, selected, Set.unmodifiable({...done, n.id}))
      : this;
  Map<String, Object> toJson() => {
    'version': 2,
    'region': region.id,
    'selected': selected,
    'done': {
      for (final id in done) id: byContent[atlas.nodes[id]!.content]!.revision,
    },
  };
  static MapProgress restore(Object? raw) {
    var progress = const MapProgress();
    if (raw is! Map || raw['version'] != 2) return progress;
    final saved = raw['done'];
    if (saved is Map) {
      for (final n in route) {
        if (saved[n.id] == byContent[n.content]?.revision) {
          progress = progress._record(n);
        }
      }
    }
    final region = Region.values.firstWhere(
      (r) => r.id == raw['region'],
      orElse: () => Region.country,
    );
    final selected = atlas.nodes[raw['selected']];
    return selected != null && selected.region == region
        ? progress.select(selected)
        : progress.go(region);
  }
}

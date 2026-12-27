import 'dart:ui' show Offset;

enum Region {
  country('bg'),
  world('bg.a1'),
  chapter('bg.a1.sofia');

  const Region(this.id);
  final String id;
}

enum StopKind { gateway, city, lesson, checkpoint, guardian, discovery }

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
  bool get completable =>
      kind == StopKind.lesson || kind == StopKind.checkpoint;
}

const directionsContent = 'a1.sofia.directions.metro.v1';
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
    metroId,
    Region.chapter,
    StopKind.lesson,
    CopyKey.metro,
    Offset(.16, .76),
    content: directionsContent,
  ),
  Stop(
    tramId,
    Region.chapter,
    StopKind.checkpoint,
    CopyKey.tram,
    Offset(.49, .54),
    requires: [metroId],
    from: metroId,
    bend: Offset(.34, .71),
  ),
  Stop(
    guardianId,
    Region.chapter,
    StopKind.guardian,
    CopyKey.guardian,
    Offset(.83, .74),
    requires: [metroId, tramId],
    from: tramId,
    bend: Offset(.63, .76),
  ),
  Stop(
    'sofia.dog',
    Region.chapter,
    StopKind.discovery,
    CopyKey.dog,
    Offset(.78, .32),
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
          (n.content != null && n.content != directionsContent) ||
          (n.kind == StopKind.lesson && n.content == null) ||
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

class MapProgress {
  const MapProgress._(this.region, this.selected, this.done);
  const MapProgress() : this._(Region.country, 'world.a1', const {});
  final Region region;
  final String selected;
  final Set<String> done;
  Stop get current => atlas.nodes[selected]!;
  Stop get next =>
      atlas.nodes[!done.contains(metroId)
          ? metroId
          : !done.contains(tramId)
          ? tramId
          : guardianId]!;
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
  MapProgress complete(String id) {
    final n = atlas.nodes[id];
    if (n == null || !n.completable || status(n) != Availability.available) {
      return this;
    }
    return MapProgress._(region, selected, Set.unmodifiable({...done, id}));
  }

  Map<String, Object> toJson() => {
    'version': 1,
    'region': region.id,
    'selected': selected,
    'done': done.toList(),
  };
  static MapProgress restore(Object? raw) {
    var progress = const MapProgress();
    if (raw is! Map || raw['version'] != 1) return progress;
    final ids = raw['done'];
    if (ids is List) {
      // Rebuild only the reachable closure, regardless of stored ordering.
      final requested = ids.whereType<String>().toSet();
      int before;
      do {
        before = progress.done.length;
        for (final id in requested) {
          progress = progress.complete(id);
        }
      } while (progress.done.length != before);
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

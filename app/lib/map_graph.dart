import 'dart:ui' show Offset;

import 'learning.dart';
import 'course.dart';
import 'curriculum.dart';
import 'sofia_ids.dart';
import 'plovdiv.dart' show numbersId, pricesId, shopId, cafeId, marketId;
export 'sofia_ids.dart';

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
  numbers,
  prices,
  shop,
  cafe,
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
    this.chapterId,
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
  final String? content, from, chapterId;
  final Region? destination;
  final Offset? bend;
  bool get completable => kind == StopKind.lesson || kind == StopKind.guardian;
}

final _overviews = List<Stop>.unmodifiable([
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
    chapterId: sofiaChapter.id,
  ),
  Stop(
    'chapter.plovdiv',
    Region.world,
    StopKind.city,
    CopyKey.plovdiv,
    Offset(.5, .71),
    destination: Region.chapter,
    chapterId: plovdivChapter.id,
  ),
  Stop(
    'chapter.varna',
    Region.world,
    StopKind.city,
    CopyKey.varna,
    Offset(.81, .37),
    planned: true,
  ),
]);
final stops = List<Stop>.unmodifiable([
  ..._overviews,
  for (final location in sofiaChapter.route) _pin(sofiaChapter, location),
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
]);

// Visual adapter only. Curriculum owns content, order and prerequisites.
Stop _pin(Chapter chapter, Location location) {
  const art = {
    numbersId: (CopyKey.numbers, Offset(.15, .43), null),
    pricesId: (CopyKey.prices, Offset(.30, .78), Offset(.15, .70)),
    shopId: (CopyKey.shop, Offset(.53, .48), Offset(.42, .64)),
    cafeId: (CopyKey.cafe, Offset(.78, .76), Offset(.65, .66)),
    marketId: (CopyKey.guardian, Offset(.84, .29), Offset(.87, .53)),
    helloId: (CopyKey.hello, Offset(.13, .36), null),
    metroId: (CopyKey.metro, Offset(.19, .79), Offset(.19, .58)),
    parkId: (CopyKey.park, Offset(.42, .55), Offset(.34, .72)),
    tramId: (CopyKey.tram, Offset(.59, .83), Offset(.47, .74)),
    foodId: (CopyKey.food, Offset(.86, .76), Offset(.74, .82)),
    guardianId: (CopyKey.guardian, Offset(.86, .32), Offset(.77, .53)),
  };
  final (key, point, bend) = art[location.stop]!;
  final required = List<String>.unmodifiable(
    course.prerequisites(location.stop),
  );
  return Stop(
    location.stop,
    Region.chapter,
    location.stop == chapter.guardian ? StopKind.guardian : StopKind.lesson,
    key,
    point,
    content: location.lesson.id,
    requires: required,
    from: required.lastOrNull,
    bend: bend,
  );
}

class MapGraph {
  MapGraph(List<Stop> source, {Curriculum? registry, String? chapterId})
    : registry = registry ?? course,
      nodes = Map.unmodifiable({for (final n in source) n.id: n}) {
    if (nodes.length != source.length) throw ArgumentError('Duplicate ID');
    bool valid(Offset p) => p.dx >= 0 && p.dx <= 1 && p.dy >= 0 && p.dy <= 1;
    final selected = this.registry.chapters[chapterId ?? sofiaChapter.id];
    if (selected == null) throw ArgumentError('Unknown chapter');
    chapter = selected;
    route = List.unmodifiable(source.where((n) => n.completable));
    if (route.length != chapter.route.length ||
        !route.indexed.every((p) => p.$2.id == chapter.route[p.$1].stop)) {
      throw ArgumentError('Incomplete or unordered chapter route');
    }
    // Chapter validation already enforces topological order, so no recursive walk.
    for (final n in source) {
      if (n.id.isEmpty ||
          !valid(n.position) ||
          (n.chapterId != null &&
              !this.registry.chapters.containsKey(n.chapterId)) ||
          (n.bend != null && !valid(n.bend!)) ||
          (n.completable != (n.content != null)) ||
          (n.content != null && this.registry.stopFor(n.content) != n.id) ||
          (n.destination != null &&
              !source.any((other) => other.region == n.destination)) ||
          (n.from != null &&
              (!n.requires.contains(n.from) ||
                  nodes[n.from]?.region != n.region))) {
        throw ArgumentError('Invalid node ${n.id}');
      }
      if (n.completable) {
        final required = this.registry.prerequisites(n.id).toList();
        if (n.planned ||
            n.requires.length != required.length ||
            !required.indexed.every((p) => n.requires[p.$1] == p.$2) ||
            (n.kind == StopKind.guardian) != (chapter.guardian == n.id)) {
          throw ArgumentError('Mismatched route ${n.id}');
        }
      }
      for (final id in n.requires) {
        final dep = nodes[id];
        if (dep == null || !dep.completable || dep.planned) {
          throw ArgumentError('Invalid prerequisite $id');
        }
      }
    }
  }
  final Curriculum registry;
  late final Chapter chapter;
  late final List<Stop> route;
  Stop? stopFor(Object? content) => nodes[registry.stopFor(content)];
  final Map<String, Stop> nodes;
  Iterable<Stop> inRegion(Region region) =>
      nodes.values.where((n) => n.region == region);
}

final atlas = MapGraph(stops);

final plovdivAtlas = MapGraph([
  ..._overviews,
  for (final location in plovdivChapter.route) _pin(plovdivChapter, location),
], chapterId: plovdivChapter.id);
final cityGraphs = Map<String, MapGraph>.unmodifiable({
  for (final g in [atlas, plovdivAtlas]) g.chapter.id: g,
});
MapGraph? graphForLesson(Object? lesson) =>
    cityGraphs.values.where((g) => g.stopFor(lesson) != null).firstOrNull;
final route = atlas.route;
Stop? stopFor(Object? content) => graphForLesson(content)?.stopFor(content);

class MapProgress {
  const MapProgress._(this.region, this.selected, this.done, this._graph);
  const MapProgress() : this._(Region.country, 'world.a1', const {}, null);
  factory MapProgress.forGraph(MapGraph graph) => MapProgress._(
    graph.route.first.region,
    graph.route.first.id,
    const {},
    graph,
  );
  final MapGraph? _graph;
  MapGraph get graph => _graph ?? atlas;
  final Region region;
  final String selected;
  final Set<String> done;
  Stop get current => graph.nodes[selected]!;
  bool get isPlovdiv => graph.chapter.id == plovdivChapter.id;
  int get total => graph.route.length - 1;
  Stop get guardian => graph.nodes[graph.chapter.guardian]!;
  MapProgress enter(MapGraph target) {
    if (!identical(graph.registry, target.registry)) return this;
    final start = MapProgress._(
      Region.chapter,
      target.route.first.id,
      done,
      target,
    );
    return start.select(start.next);
  }

  MapProgress resetChapter() {
    final remaining = Set<String>.unmodifiable(
      done.difference(graph.route.map((n) => n.id).toSet()),
    );
    return MapProgress._(
      region,
      region == Region.chapter ? graph.route.first.id : selected,
      remaining,
      _graph,
    );
  }

  String? cityCount(Stop city) {
    final c = graph.registry.chapters[city.chapterId];
    if (c == null) return null;
    final regular = c.route.where((n) => n.stop != c.guardian);
    return '${regular.where((n) => done.contains(n.stop)).length}/${regular.length}';
  }

  bool get finished => done.contains(graph.chapter.guardian);
  int get count => graph.route
      .where((n) => n.kind == StopKind.lesson && done.contains(n.id))
      .length;
  Stop get next => graph.route.firstWhere(
    (n) => !done.contains(n.id),
    orElse: () => graph.route.first,
  );
  Availability status(Stop n) {
    if (!identical(graph.nodes[n.id], n)) return Availability.locked;
    if (n.planned) return Availability.planned;
    if (n.chapterId != null &&
        done.contains(graph.registry.chapters[n.chapterId]?.guardian)) {
      return Availability.completed;
    }
    if (n.completable
        ? !graph.registry.eligible(n.id, done)
        : !done.containsAll(n.requires)) {
      return Availability.locked;
    }
    return done.contains(n.id)
        ? Availability.completed
        : Availability.available;
  }

  bool eligible(Stop n) =>
      status(n) == Availability.available ||
      status(n) == Availability.completed;
  MapProgress select(Stop n) => identical(graph.nodes[n.id], n)
      ? MapProgress._(n.region, n.id, done, cityGraphs[n.chapterId] ?? _graph)
      : this;
  MapProgress go(Region target) => select(
    target == Region.chapter
        ? next
        : graph
                  .inRegion(target)
                  .where((n) => n.chapterId == graph.chapter.id)
                  .firstOrNull ??
              graph.inRegion(target).where(eligible).firstOrNull ??
              next,
  );
  MapProgress complete(Completion result) {
    final updated = graph.registry.complete(graph.chapter.id, done, result);
    return identical(updated, done)
        ? this
        : MapProgress._(region, selected, updated, _graph);
  }

  Map<String, Object> toJson() => {
    'version': 2,
    'region': region == Region.chapter ? graph.chapter.id : region.id,
    'selected': selected,
    if (region != Region.chapter && isPlovdiv) 'chapter': graph.chapter.id,
    'done': graph.registry.encode(done),
  };
  static MapProgress restore(Object? raw, {MapGraph? graph}) {
    if (graph == null && raw is Map && raw['version'] == 2) {
      final region = raw['region'];
      final id = region == Region.world.id
          ? atlas.nodes[raw['selected']]?.chapterId ?? raw['chapter']
          : region == Region.country.id
          ? raw['chapter']
          : region;
      if (id == plovdivChapter.id) graph = plovdivAtlas;
    }
    final initial = graph == null
        ? const MapProgress()
        : MapProgress.forGraph(graph);
    if (raw is! Map || raw['version'] != 2) return initial;
    final g = initial.graph;
    final progress = MapProgress._(
      initial.region,
      initial.selected,
      g.registry.restore(raw['done']),
      graph,
    );
    final region = raw['region'] == g.chapter.id
        ? Region.chapter
        : Region.values.firstWhere(
            (r) => r != Region.chapter && r.id == raw['region'],
            orElse: () => initial.region,
          );
    final selected = g.nodes[raw['selected']];
    return selected != null && selected.region == region
        ? progress.select(selected)
        : progress.go(region);
  }
}

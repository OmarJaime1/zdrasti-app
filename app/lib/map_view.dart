import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kuker_art.dart';
import 'kuker_state.dart';
import 'l10n/app_localizations.dart';
import 'map_graph.dart';
import 'map_terrain.dart';

extension StatusText on Availability {
  String label(AppLocalizations s) => switch (this) {
    Availability.locked => s.locked,
    Availability.planned => s.planned,
    Availability.available => s.available,
    Availability.completed => s.completed,
  };
  IconData get icon => switch (this) {
    Availability.locked => Icons.lock_outline,
    Availability.planned => Icons.schedule,
    Availability.available => Icons.play_circle_outline,
    Availability.completed => Icons.check_circle,
  };
}

extension StopText on Stop {
  String title(AppLocalizations s) => switch (copy) {
    CopyKey.a1 => s.world,
    CopyKey.a2 => s.a2,
    CopyKey.b1 => s.b1,
    CopyKey.b2 => s.b2,
    CopyKey.c1 => s.c1,
    CopyKey.c2 => s.c2,
    CopyKey.sofia => s.city,
    CopyKey.plovdiv => s.plovdiv,
    CopyKey.varna => s.varna,
    CopyKey.hello => s.greetings,
    CopyKey.food => s.bakeryVisit,
    CopyKey.park => s.parkVisit,
    CopyKey.culture => s.culture,
    CopyKey.metro => s.directions,
    CopyKey.tram => s.transport,
    CopyKey.guardian => s.guardian,
    CopyKey.dog => s.dog,
    CopyKey.numbers => s.numbersPin,
    CopyKey.prices => s.pricesPin,
    CopyKey.shop => s.shopPin,
    CopyKey.cafe => s.cafePin,
  };
  IconData get icon => switch (kind) {
    StopKind.gateway => Icons.explore_outlined,
    StopKind.city => Icons.location_city,
    StopKind.lesson => switch (copy) {
      CopyKey.hello => Icons.waving_hand,
      CopyKey.park => Icons.park,
      CopyKey.food => Icons.bakery_dining,
      CopyKey.tram => Icons.tram,
      CopyKey.numbers => Icons.pin,
      CopyKey.prices => Icons.sell_outlined,
      CopyKey.shop => Icons.shopping_basket_outlined,
      CopyKey.cafe => Icons.local_cafe_outlined,
      _ => Icons.subway,
    },
    StopKind.guardian => Icons.shield_outlined,
    StopKind.discovery =>
      copy == CopyKey.culture ? Icons.menu_book : Icons.pets,
  };
}

class MapView extends StatefulWidget {
  const MapView({
    super.key,
    required this.progress,
    required this.outfit,
    required this.offline,
    required this.winter,
    required this.list,
    required this.toggle,
    required this.select,
  });
  final MapProgress progress;
  final Outfit outfit;
  final bool offline, winter, list;
  final VoidCallback toggle;
  final ValueChanged<Stop> select;
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final camera = TransformationController();
  final frame = GlobalKey();
  @override
  void dispose() {
    camera.dispose();
    super.dispose();
  }

  void zoom(double factor) {
    final size = frame.currentContext!.size!;
    final focus = size.center(Offset.zero);
    final point = camera.toScene(focus);
    final scale = (camera.value.getMaxScaleOnAxis() * factor).clamp(1.0, 3.0);
    double bound(double center, double value, double extent) =>
        (center - value * scale).clamp(extent * (1 - scale), 0.0);
    camera.value = Matrix4.identity()
      ..translateByDouble(
        bound(focus.dx, point.dx, size.width),
        bound(focus.dy, point.dy, size.height),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final p = widget.progress;
    final nodes = p.graph.inRegion(p.region);
    Widget control(String tooltip, IconData icon, VoidCallback press) =>
        IconButton(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          tooltip: tooltip,
          onPressed: press,
          icon: Icon(icon),
        );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: widget.toggle,
                  icon: Icon(widget.list ? Icons.map_outlined : Icons.list),
                  label: Text(widget.list ? s.showMap : s.showList),
                ),
                if (!widget.list)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      control(s.zoomOut, Icons.remove, () => zoom(.8)),
                      control(s.zoomIn, Icons.add, () => zoom(1.25)),
                      control(
                        s.recenter,
                        Icons.center_focus_strong,
                        () => camera.value = Matrix4.identity(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (widget.list)
            for (final node in nodes)
              ListTile(
                key: ValueKey('list-${node.id}'),
                selected: node.id == p.selected,
                selectedTileColor: t.colorScheme.primaryContainer,
                leading: Icon(node.icon),
                title: Text(node.title(s)),
                subtitle: Text(
                  [p.status(node).label(s), ?p.cityCount(node)].join(' · '),
                ),
                trailing: Icon(p.status(node).icon),
                onTap: () => widget.select(node),
              )
          else ...[
            LayoutBuilder(
              builder: (context, box) {
                final size = Size(
                  box.maxWidth,
                  (box.maxWidth * .58).clamp(292.0, 420.0),
                );
                final pinWidth = p.region == Region.world ? 86.0 : 64.0;
                return SizedBox.fromSize(
                  key: frame,
                  size: size,
                  child: _Frame(
                    key: ValueKey(size),
                    camera: camera,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: MapTerrain(
                                p.region,
                                widget.winter,
                                t.brightness == Brightness.dark,
                                p.graph,
                              ),
                            ),
                          ),
                        ),
                        for (final node in nodes)
                          Positioned(
                            left: size.width * node.position.dx - pinWidth / 2,
                            top: size.height * node.position.dy - 24,
                            width: pinWidth,
                            height: 48,
                            child: _pin(context, node),
                          ),
                        _Marker(
                          progress: p,
                          size: size,
                          outfit: widget.outfit,
                          offline: widget.offline,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(s.mapHint, style: t.textTheme.bodySmall),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final status in nodes.map(p.status).toSet())
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      Icon(status.icon, size: 18),
                      Text(status.label(s), style: t.textTheme.labelMedium),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pin(BuildContext context, Stop n) {
    final s = AppLocalizations.of(context)!;
    final p = widget.progress;
    final status = p.status(n);
    final label = s.nodeLabel(
      status.label(s),
      [n.title(s), ?p.cityCount(n)].join(' · '),
    );
    final active = n.id == p.selected;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      selected: active,
      label: label,
      button: true,
      excludeSemantics: true,
      onTap: () => widget.select(n),
      child: Tooltip(
        message: label,
        child: FilledButton(
          key: ValueKey('map-${n.id}'),
          onPressed: () => widget.select(n),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 48),
            backgroundColor: active ? colors.primary : colors.surface,
            foregroundColor: active ? colors.onPrimary : colors.onSurface,
            elevation: 3,
            side: BorderSide(
              color: active ? const Color(0xffffc650) : colors.onSurface,
              width: active ? 3 : 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (n.kind == StopKind.gateway || n.kind == StopKind.city)
                Flexible(
                  child: FittedBox(
                    child: Text(
                      [n.title(s), ?p.cityCount(n)].join('\n'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              else
                Icon(n.icon, size: 22),
              const SizedBox(width: 3),
              Icon(status.icon, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// A different viewport size starts with a fitted camera.
class _Frame extends StatefulWidget {
  const _Frame({super.key, required this.camera, required this.child});
  final TransformationController camera;
  final Widget child;
  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  @override
  void initState() {
    super.initState();
    widget.camera.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: widget.camera,
    minScale: 1,
    maxScale: 3,
    boundaryMargin: const EdgeInsets.all(32),
    child: widget.child,
  );
}

class _Marker extends StatefulWidget {
  const _Marker({
    required this.progress,
    required this.size,
    required this.outfit,
    required this.offline,
  });
  final MapProgress progress;
  final Size size;
  final Outfit outfit;
  final bool offline;
  @override
  State<_Marker> createState() => _MarkerState();
}

class _MarkerState extends State<_Marker> with SingleTickerProviderStateMixin {
  late final AnimationController travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late Stop at;
  List<Offset> route = [];
  bool reduced = false;
  bool reachable(Stop n) =>
      widget.progress.eligible(n) && n.kind != StopKind.discovery;
  @override
  void initState() {
    super.initState();
    final p = widget.progress;
    at = reachable(p.current) ? p.current : p.go(p.region).current;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      travel.stop();
      route = [];
    }
  }

  @override
  void didUpdateWidget(_Marker old) {
    super.didUpdateWidget(old);
    final target = widget.progress.current;
    if (target.id == at.id || !reachable(target)) return;
    final edge = target.from == at.id
        ? target
        : at.from == target.id
        ? at
        : null;
    final animate = edge != null && !reduced && !travel.isAnimating;
    travel.stop();
    route = [];
    if (animate) {
      route = [at.position, ?edge.bend, target.position];
      travel.forward(from: 0);
    }
    at = target;
  }

  @override
  void dispose() {
    travel.dispose();
    super.dispose();
  }

  Offset get position {
    if (route.isEmpty) return at.position;
    final step = travel.value * (route.length - 1);
    final i = math.min(step.floor(), route.length - 2);
    return Offset.lerp(route[i], route[i + 1], step - i)!;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: travel,
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: KukerArt(
          pose: widget.offline ? Pose.sleepy : Pose.idle,
          outfit: widget.outfit,
          cap: widget.offline,
          reduced: true,
          sequence: 0,
        ),
      ),
    ),
    builder: (_, child) {
      final point = position;
      return Positioned(
        left: widget.size.width * point.dx - 28,
        top: widget.size.height * point.dy - 79,
        width: 56,
        height: 56,
        child: child!,
      );
    },
  );
}

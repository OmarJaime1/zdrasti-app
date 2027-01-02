import 'package:flutter/material.dart';
import 'adventure.dart';
import 'audio_backend.dart';
import 'audio_controller.dart';
import 'audio_catalog.dart';
import 'assessment_page.dart';
import 'map_graph.dart';
import 'kuker.dart';
import 'kuker_state.dart';
import 'destinations.dart';
import 'study.dart';
import 'l10n/app_localizations.dart';
import 'lesson.dart';
import 'learning.dart';
import 'rewards.dart';
import 'course.dart';
import 'preferences.dart';
import 'theme.dart';
import 'demo_pack.dart';
import 'network.dart';

class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.preferences,
    this.network,
    this.readiness,
    this.createPlayer = BundledPlayer.new,
    this.pack = DemoPack.manifest,
  });
  final NetworkSource? network;
  final Future<bool?>? readiness;
  final ClipPlayer Function() createPlayer;
  final Object? pack;
  final Preferences preferences;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  late final AudioController audio;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) audio.stopAll();
  }

  int selected = 0;
  StudySection section = StudySection.home;
  void openStudy(StudySection next) {
    audio.stop(Channel.speech);
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() => section = next);
  }

  RewardGain? gain;

  final companion = KukerController();
  final scroll = ScrollController();
  late final NetworkMonitor? monitor;
  LinkState get link => monitor?.value ?? LinkState.unknown;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    audio = AudioController(widget.preferences, create: widget.createPlayer);
    AudioCatalog.validate(ClipId.values, course.lessons);
    monitor = widget.network == null ? null : NetworkMonitor(widget.network!);
    monitor?.addListener(_changed);
  }

  void _changed() {
    companion.setOffline(link == LinkState.offline);
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    audio.dispose();
    monitor?.dispose();
    companion.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(int page) {
    audio.stop(Channel.speech);
    audio.stop(Channel.effects);
    if (selected == 3 && page != 3) {
      companion.react(Pose.idle);
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      gain = null;
      selected = page;
      section = StudySection.home;
    });
  }

  void navigate(Region region) {
    final p = widget.preferences;
    gain = null;
    p.update(() => p.progress = p.progress.go(region));
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void resumeSaved() {
    final p = widget.preferences;
    final g = graphForLesson(p.attempt?.lesson.id);
    final node = g?.stopFor(p.attempt?.lesson.id);
    if (g == null ||
        node == null ||
        !course.eligible(node.id, p.progress.done)) {
      return;
    }
    p.update(() => p.progress = p.progress.enter(g).select(node));
    if (scroll.hasClients) scroll.jumpTo(0);
    openLesson(node);
  }

  Future<void> openCheck(bool review) async {
    final p = widget.preferences;
    if (p.progress.graph.chapter.assessment == null ||
        !p.canAssess ||
        !DemoPack.supports(widget.pack, p.instruction) ||
        (review && p.latest == null)) {
      return;
    }
    audio.stopAll();
    if (!review) p.beginAssessment();
    setState(() => gain = null);
    final lesson = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) =>
            AssessmentPage(preferences: p, network: monitor, review: review),
      ),
    );
    if (!mounted || lesson == null) return;
    final node = stopFor(lesson);
    if (node != null) await openLesson(node);
  }

  Future<void> openLesson(Stop node) async {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final p = widget.preferences;
    if (!DemoPack.supports(widget.pack, p.instruction)) return;
    if (!node.completable ||
        !p.progress.eligible(node) ||
        !identical(p.progress.graph.nodes[node.id], node)) {
      return;
    }
    final target = course.lessons[node.content]!;
    final previous = p.attempt;
    if (previous != null && previous.lesson != target) {
      final s = AppLocalizations.of(context)!;
      final replace = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(s.switchTitle),
          content: Text(s.switchNote),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.discard),
            ),
          ],
        ),
      );
      if (!mounted ||
          replace != true ||
          !identical(p.attempt, previous) ||
          !p.progress.eligible(node)) {
        return;
      }
    }
    setState(() => gain = null);
    if (p.attempt?.lesson != target) {
      p.update(() => p.attempt = Attempt(target));
    }
    final session = p.attempt!;
    final result = await Navigator.of(context).push<Completion>(
      PageRouteBuilder<Completion>(
        transitionDuration: reduce
            ? Duration.zero
            : const Duration(milliseconds: 200),
        reverseTransitionDuration: reduce
            ? Duration.zero
            : const Duration(milliseconds: 150),
        pageBuilder: (_, animation, secondary) => Lesson(
          audio: audio,
          session: session,
          preferences: p,
          outfit: widget.preferences.outfit,
          network: monitor,
          instruction: widget.preferences.instruction,
        ),
        transitionsBuilder: (_, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (mounted) {
      audio.stop(Channel.speech);
      audio.stop(Channel.effects);
    }
    if (mounted &&
        result != null &&
        identical(p.attempt, session) &&
        session.recap &&
        identical(result.lesson, target) &&
        result.revision == session.lesson.revision) {
      setState(() => gain = p.finish(session, result));
      if (scroll.hasClients) scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preferences;
    final s = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 800;
    final compact =
        width < 400 || MediaQuery.textScalerOf(context).scale(12) > 14;
    final pages = [
      (Icons.explore_outlined, s.adventure),
      (Icons.menu_book_outlined, s.study),
      (Icons.forum_outlined, s.teacher),
      (Icons.pets_outlined, s.kuker),
      (Icons.person_outline, s.profile),
    ];
    final page = switch (selected) {
      0 => Adventure(
        gain: gain,
        onCheck: openCheck,
        dismissGain: () => setState(() => gain = null),
        preferences: p,
        navigate: navigate,
        offline: companion.offline,
        resumeSaved: resumeSaved,
        onLesson: DemoPack.supports(widget.pack, p.instruction)
            ? openLesson
            : null,
      ),
      1 => Study(audio: audio, section: section, open: openStudy),
      2 => Teacher(onStudy: () => change(1)),
      3 => Kuker(preferences: p, controller: companion),
      _ => Profile(p: p, audio: audio),
    };
    return PopScope(
      canPop: selected == 0 && p.progress.region == Region.country,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (selected == 1 && section != StudySection.home) {
          openStudy(StudySection.home);
        } else if (selected != 0) {
          change(0);
        } else if (p.progress.region != Region.country) {
          navigate(
            p.progress.region == Region.chapter ? Region.world : Region.country,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: wide ? 32 : 16,
          title: Text(
            s.brand,
            style: TextStyle(
              color: colors.secondary,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          actions: [
            if (p.winter) Icon(Icons.ac_unit, color: colors.primary),
            TextButton(
              onPressed: () =>
                  p.update(() => p.ui = p.ui == 'en' ? 'es' : 'en'),
              child: Tooltip(message: s.language, child: Text(s.languageCode)),
            ),
            PopupMenuButton<ThemeMode>(
              tooltip: s.appearance,
              initialValue: p.mode,
              icon: const Icon(Icons.brightness_6_outlined),
              onSelected: (value) => p.update(() => p.mode = value),
              itemBuilder: (_) => [
                PopupMenuItem(value: ThemeMode.system, child: Text(s.system)),
                PopupMenuItem(value: ThemeMode.light, child: Text(s.light)),
                PopupMenuItem(value: ThemeMode.dark, child: Text(s.dark)),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                backgroundColor: colors.surfaceContainerLow,
                selectedIndex: selected,
                onDestinationSelected: change,
                labelBehavior: compact
                    ? NavigationDestinationLabelBehavior.alwaysHide
                    : NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  for (final (icon, label) in pages)
                    NavigationDestination(
                      icon: Icon(icon),
                      tooltip: label,
                      label: label,
                    ),
                ],
              ),
        body: SafeArea(
          child: Row(
            children: [
              if (wide) ...[
                SizedBox(
                  width: 232,
                  child: ListView(
                    padding: Space.inset,
                    children: [
                      for (final (i, item) in pages.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            selected: i == selected,
                            selectedTileColor: colors.primary,
                            selectedColor: colors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            leading: Icon(item.$1),
                            title: Text(item.$2),
                            onTap: () => change(i),
                          ),
                        ),
                    ],
                  ),
                ),
                VerticalDivider(width: 1, color: colors.outlineVariant),
              ],
              Expanded(
                child: SingleChildScrollView(
                  controller: scroll,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Padding(
                        padding: EdgeInsets.all(
                          wide ? Space.page : Space.medium,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            NetworkLabel(link),
                            if (widget.readiness != null && selected == 0)
                              FutureBuilder<bool?>(
                                future: widget.readiness,
                                builder: (_, snapshot) {
                                  if (snapshot.connectionState !=
                                      ConnectionState.done) {
                                    return Text(s.preparing);
                                  }
                                  if (snapshot.data == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      snapshot.data!
                                          ? s.prepared
                                          : s.prepareFailed,
                                    ),
                                  );
                                },
                              ),
                            if (p.storageError) Text(s.storageError),
                            Semantics(
                              header: true,
                              child: Text(
                                pages[selected].$2,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                            ),
                            Space.gap,
                            page,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

part of 'study.dart';

class _Review extends StatefulWidget {
  const _Review(this.p, this.finish);
  final Preferences p;
  final VoidCallback finish;
  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> with WidgetsBindingObserver {
  ReviewGroup? group;
  List<Round>? session;
  Timer? timer;
  final anchor = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  void refresh() {
    timer?.cancel();
    if (session == null) {
      timer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
      setState(() {});
    } else {
      timer?.cancel();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void select(Batch? batch) {
    setState(
      () => session = batch == null
          ? null
          : widget.p.revision.plan(group).session(batch),
    );
    if (session?.isEmpty ?? false) session = null;
    refresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(anchor.currentContext!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final plan = widget.p.revision.plan(group);
    final date = plan.next?.toLocal();
    final local = MaterialLocalizations.of(context);
    return Column(
      key: anchor,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Space.gap,
        if (session != null)
          _Quiz(
            widget.p,
            session!,
            () => select(null),
            s.revExit,
            finishReview: widget.finish,
          )
        else ...[
          _Filters<ReviewGroup>(
            {
              null: s.allItems,
              ReviewGroup.letters: s.revLetters,
              ReviewGroup.words: s.revWords,
            },
            group,
            (v) => setState(() => group = v),
          ),
          Space.gap,
          Card(
            child: Padding(
              padding: Space.inset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${s.revDue} · ${plan.due.length}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (plan.due.isEmpty) Text(s.revNone),
                  Text('${s.revAgain} · ${plan.difficult}'),
                  Text('${s.revNew} · ${plan.fresh.length}'),
                  if (date != null)
                    Text(
                      '${s.revLater} · ${local.formatMediumDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}',
                    ),
                ],
              ),
            ),
          ),
          Space.gap,
          if (plan.due.isNotEmpty)
            FilledButton(
              onPressed: () => select(Batch.due),
              child: Text(s.revStart),
            ),
          if (plan.fresh.isNotEmpty)
            FilledButton.tonal(
              onPressed: () => select(Batch.fresh),
              child: Text(s.revFresh),
            ),
          if (plan.early.isNotEmpty)
            OutlinedButton(
              onPressed: () => select(Batch.early),
              child: Text(s.revEarly),
            ),
          Space.gap,
          Text(s.revInfo),
        ],
      ],
    );
  }
}

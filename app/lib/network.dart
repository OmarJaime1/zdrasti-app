import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';

NetworkSource platformNetwork() => DeviceNetwork();

enum LinkState { unknown, offline, available }

abstract interface class NetworkSource {
  Future<LinkState> check();
  Stream<LinkState> get changes;
}

class DeviceNetwork implements NetworkSource {
  final _device = Connectivity();
  static LinkState classify(List<ConnectivityResult> links) {
    if (links.isEmpty) return LinkState.unknown;
    return links.any((e) => e != ConnectivityResult.none)
        ? LinkState.available
        : LinkState.offline;
  }

  @override
  Future<LinkState> check() async =>
      classify(await _device.checkConnectivity());
  @override
  Stream<LinkState> get changes => _device.onConnectivityChanged.map(classify);
}

class NetworkMonitor extends ValueNotifier<LinkState>
    with WidgetsBindingObserver {
  NetworkMonitor(this.source) : super(LinkState.unknown) {
    WidgetsBinding.instance.addObserver(this);
    _events = source.changes.listen(
      _accept,
      onError: (Object _) => _accept(LinkState.unknown),
    );
    refresh();
  }
  final NetworkSource source;
  late final StreamSubscription<LinkState> _events;
  int _revision = 0;
  bool _closed = false;
  void _accept(LinkState next) {
    if (_closed) return;
    _revision++;
    value = next;
  }

  Future<void> refresh() async {
    final revision = ++_revision;
    LinkState result;
    try {
      result = await source.check().timeout(const Duration(seconds: 5));
    } catch (_) {
      result = LinkState.unknown;
    }
    if (revision == _revision) _accept(result);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  @override
  void dispose() {
    _closed = true;
    WidgetsBinding.instance.removeObserver(this);
    _events.cancel();
    super.dispose();
  }
}

class NetworkLabel extends StatelessWidget {
  const NetworkLabel(this.state, {super.key});
  final LinkState state;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final (icon, label) = switch (state) {
      LinkState.unknown => (Icons.help_outline, s.networkUnknown),
      LinkState.offline => (Icons.cloud_off_outlined, s.networkOffline),
      LinkState.available => (Icons.network_check, s.networkAvailable),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

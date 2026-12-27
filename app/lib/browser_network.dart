import 'dart:async';
import 'package:web/web.dart' as web;
import 'network.dart';

NetworkSource platformNetwork() => BrowserNetwork();

class BrowserNetwork implements NetworkSource {
  LinkState get current =>
      web.window.navigator.onLine ? LinkState.available : LinkState.offline;
  @override
  Future<LinkState> check() async => current;
  @override
  Stream<LinkState> get changes => Stream.multi((events) {
    final online = const web.EventStreamProvider<web.Event>(
      'online',
    ).forTarget(web.window).listen((_) => events.add(current));
    final offline = const web.EventStreamProvider<web.Event>(
      'offline',
    ).forTarget(web.window).listen((_) => events.add(current));
    events.onCancel = () async {
      await online.cancel();
      await offline.cancel();
    };
  });
}

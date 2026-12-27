import 'dart:js_interop';

@JS('zdrastiReady')
external JSPromise<JSBoolean>? get _ready;

Future<bool?> preparation() async {
  final signal = _ready;
  if (signal == null) return null;
  try {
    return (await signal.toDart.timeout(const Duration(seconds: 60))).toDart;
  } catch (_) {
    return false;
  }
}

import 'package:flutter/services.dart';

/// Hardware page-turn buttons (volume and page keys) on Android; see
/// `MainActivity.kt`. While enabled, the activity consumes those keys, so
/// they turn pages instead of changing the volume.
///
/// Each open reader holds a [PageKeyClaim]; the latest one decides (a
/// chant's score opened over the Mass), and when it is released the one
/// below takes the keys back as it left them.
class PageKeys {
  static const _channel = MethodChannel('missale/page_keys');
  static final _claims = <PageKeyClaim>[];
  static bool? _sent;

  /// Claims the buttons: [onTurn] gets +1 (next) or -1 (previous) for each
  /// press while this is the latest claim and [enabled].
  static PageKeyClaim claim(
    void Function(int direction) onTurn, {
    bool enabled = false,
  }) {
    final c = PageKeyClaim._(onTurn, enabled);
    _claims.add(c);
    _update();
    return c;
  }

  static void _update() {
    final top = _claims.lastOrNull;
    _channel.setMethodCallHandler(
      top == null
          ? null
          : (call) async {
              if (call.method == 'turn') {
                _claims.lastOrNull?._onTurn(call.arguments as int);
              }
            },
    );
    final enabled = top?._enabled ?? false;
    if (_sent == enabled) return;
    _sent = enabled;
    _send(enabled);
  }

  static Future<void> _send(bool enabled) async {
    try {
      await _channel.invokeMethod('setEnabled', enabled);
    } on MissingPluginException {
      // Not on Android (or in tests): nothing to intercept.
    }
  }
}

class PageKeyClaim {
  PageKeyClaim._(this._onTurn, this._enabled);

  final void Function(int direction) _onTurn;
  bool _enabled;

  /// Whether the buttons turn pages for this claim (page mode).
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    if (PageKeys._claims.contains(this)) PageKeys._update();
  }

  /// Gives the buttons back to the claim below, or to the system.
  void release() {
    if (PageKeys._claims.remove(this)) PageKeys._update();
  }
}

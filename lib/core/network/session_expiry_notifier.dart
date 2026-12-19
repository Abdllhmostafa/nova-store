import 'dart:async';

import 'package:injectable/injectable.dart';

@lazySingleton
class SessionExpiryNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();
  DateTime? _lastNotifiedAt;
  final Duration _cooldown;

  SessionExpiryNotifier() : _cooldown = const Duration(seconds: 3);

  SessionExpiryNotifier.withCooldown(Duration cooldown) : _cooldown = cooldown;

  Stream<void> get onSessionExpired => _controller.stream;

  void notifySessionExpired() {
    final now = DateTime.now();
    if (_lastNotifiedAt != null &&
        now.difference(_lastNotifiedAt!) < _cooldown) {
      return;
    }
    _lastNotifiedAt = now;
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  void reset() {
    _lastNotifiedAt = null;
  }

  @disposeMethod
  void dispose() {
    _controller.close();
  }
}

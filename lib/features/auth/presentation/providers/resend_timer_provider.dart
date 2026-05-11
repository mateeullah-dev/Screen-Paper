import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'resend_timer_provider.g.dart';

@riverpod
class ResendTimerNotifier extends _$ResendTimerNotifier {
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    return 0;
  }

  void start() {
    _timer?.cancel();
    state = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state > 0) {
        state = state - 1;
      } else {
        _timer?.cancel();
      }
    });
  }

  void reset() {
    _timer?.cancel();
    state = 0;
  }
}

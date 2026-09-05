import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'time_providers.dart';

/// How often the visible countdowns need to be recomputed.
enum TickResolution {
  /// An h:m:s display is on screen.
  second(Duration(seconds: 1)),

  /// Only day- or month-resolution displays are visible.
  minute(Duration(minutes: 1));

  const TickResolution(this.interval);
  final Duration interval;
}

/// The most granular resolution any currently mounted view needs.
///
/// Views raise this while they are on screen; the ticker follows it. Never run
/// a one-second timer to update a screen showing days (technical-design.md §3.2).
final class TickResolutionController extends Notifier<TickResolution> {
  final _claims = <Object>{};

  @override
  TickResolution build() => TickResolution.minute;

  /// Registers a claim on second resolution. The returned callback releases it.
  VoidCallback claimSecondResolution(Object token) {
    _claims.add(token);
    state = TickResolution.second;
    return () {
      _claims.remove(token);
      if (_claims.isEmpty) state = TickResolution.minute;
    };
  }
}

final tickResolutionProvider =
    NotifierProvider<TickResolutionController, TickResolution>(
      TickResolutionController.new,
    );

/// Emits the current instant at the resolution the UI actually needs, and
/// pauses entirely while the app is backgrounded.
///
/// Every time-varying widget watches this rather than owning a timer, so the
/// whole app ticks once per interval instead of once per visible countdown.
final tickerProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final resolution = ref.watch(tickResolutionProvider);
  final isForeground = ref.watch(appLifecycleProvider);

  final controller = StreamController<DateTime>();
  Timer? timer;

  void start() {
    controller.add(clock.nowUtc());
    timer = Timer.periodic(
      resolution.interval,
      (_) => controller.add(clock.nowUtc()),
    );
  }

  if (isForeground) {
    start();
  }

  ref.onDispose(() {
    timer?.cancel();
    controller.close();
  });

  return controller.stream;
});

/// Tracks whether the app is in the foreground, so the ticker can stand down.
final class AppLifecycleNotifier extends Notifier<bool>
    with WidgetsBindingObserver {
  @override
  bool build() {
    final binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.lifecycleState != AppLifecycleState.paused;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `state` is the lifecycle argument; `this.state` is the notifier's own.
    this.state = state == AppLifecycleState.resumed;
  }
}

final appLifecycleProvider = NotifierProvider<AppLifecycleNotifier, bool>(
  AppLifecycleNotifier.new,
);

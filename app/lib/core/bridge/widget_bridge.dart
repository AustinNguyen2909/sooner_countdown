import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../env/env.dart';
import '../result/result.dart';
import 'widget_payload.dart';

/// Writes the widget payload to shared storage and asks the native side to
/// re-render (technical-design.md §9).
///
/// Native modules never contain business logic — they read this payload and
/// render it. Any countdown arithmetic beyond "format this instant" lives in
/// Dart (§2.2).
abstract interface class WidgetBridge {
  Future<Result<void>> write(WidgetPayload payload);
  Future<void> reloadAll();
}

final class HomeWidgetBridge implements WidgetBridge {
  const HomeWidgetBridge();

  static const String _payloadKey = 'sooner_payload';
  static const String _iosWidgetName = 'SoonerWidget';
  static const String _androidWidgetProvider = 'SoonerGlanceReceiver';

  @override
  Future<Result<void>> write(WidgetPayload payload) async {
    try {
      await HomeWidget.setAppGroupId(Env.appGroupId);
      await HomeWidget.saveWidgetData<String>(
        _payloadKey,
        jsonEncode(payload.toJson()),
      );
      await reloadAll();
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  @override
  Future<void> reloadAll() => HomeWidget.updateWidget(
    iOSName: _iosWidgetName,
    androidName: _androidWidgetProvider,
  );
}

/// Used in tests and on platforms with no widget surface.
final class NoopWidgetBridge implements WidgetBridge {
  const NoopWidgetBridge();

  @override
  Future<Result<void>> write(WidgetPayload payload) async =>
      const Result.ok(null);

  @override
  Future<void> reloadAll() async {}
}

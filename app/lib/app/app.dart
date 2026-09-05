import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'session.dart';
import 'theme.dart';

/// Six launch locales (technical-design.md §17).
const List<Locale> supportedLocales = [
  Locale('en'),
  Locale('es'),
  Locale('pt', 'BR'),
  Locale('de'),
  Locale('fr'),
  Locale('ja'),
];

class SoonerApp extends ConsumerStatefulWidget {
  const SoonerApp({super.key});

  @override
  ConsumerState<SoonerApp> createState() => _SoonerAppState();
}

class _SoonerAppState extends ConsumerState<SoonerApp> {
  @override
  void initState() {
    super.initState();
    // Starts entitlement, notifications, ads consent, the midnight rollover
    // and the first sync pass. Deliberately after the first frame so none of it
    // delays the countdown appearing.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(sessionCoordinatorProvider).start(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      title: 'Sooner',
      theme: SoonerTheme.light(),
      darkTheme: SoonerTheme.dark(),
      themeMode: ThemeMode.system,
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'providers.dart';
import 'splash/ca_splash.dart';
import '../data/db/app_database.dart';
import '../domain/models/models.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CaBootApp());
}

/// 主界面先画在开屏底下，再淡出开屏，避免换掉整棵 MaterialApp。
class CaBootApp extends StatefulWidget {
  const CaBootApp({super.key});

  @override
  State<CaBootApp> createState() => _CaBootAppState();
}

class _CaBootAppState extends State<CaBootApp> {
  AppDatabase? _db;
  AppSettings? _settings;
  var _splashCover = true;
  var _hideSplash = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepare());
    });
  }

  Future<void> _prepare() async {
    final (db, settings) = await CaSplash.prepare(context);
    if (!mounted) return;
    setState(() {
      _db = db;
      _settings = settings;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final disable = View.of(context).platformDispatcher.accessibilityFeatures.disableAnimations;
        setState(() {
          _hideSplash = true;
          if (disable) _splashCover = false;
        });
      });
    });
  }

  void _onSplashFadeEnd() {
    if (!_hideSplash || !_splashCover) return;
    setState(() => _splashCover = false);
  }

  @override
  Widget build(BuildContext context) {
    final disable = View.of(context).platformDispatcher.accessibilityFeatures.disableAnimations;
    final ready = _db != null && _settings != null;
    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (ready)
              ProviderScope(
                overrides: [
                  appDatabaseProvider.overrideWithValue(_db!),
                  bootSettingsProvider.overrideWithValue(_settings!),
                ],
                child: const CaApp(),
              ),
            if (_splashCover)
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _hideSplash ? 0 : 1,
                  duration: disable ? Duration.zero : CaSplash.fadeDuration,
                  curve: Curves.easeOutCubic,
                  onEnd: _onSplashFadeEnd,
                  child: const CaSplashLayer(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

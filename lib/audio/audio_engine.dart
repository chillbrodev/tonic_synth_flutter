import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:tonic_synth_flutter/logger.dart';

/// Lazily initializes SoLoud the first time a synth needs audio output.
///
/// Opening the audio device can fail or stall on some Android devices, so it
/// is kept off the startup path and bounded by a timeout.
abstract final class AudioEngine {
  static const Duration initTimeout = Duration(seconds: 5);

  static Future<void>? _pending;

  static Future<void> ensureInitialized() {
    if (SoLoud.instance.isInitialized) return Future.value();
    // A timed-out init may still complete, so later callers wait on the same
    // attempt rather than starting a second one.
    final pending = _pending ??= _initialize();
    return pending.timeout(initTimeout);
  }

  static Future<void> _initialize() async {
    try {
      await SoLoud.instance.init();
      logger.d('[AudioEngine] SoLoud initialized');
    } catch (e) {
      logger.e('[AudioEngine] SoLoud init failed: $e');
      _pending = null;
      rethrow;
    }
  }
}

import 'package:flutter/foundation.dart';

/// Isolated compile-time toggle for the dev-only short focus timer preset (ADR-022).
///
/// Set [kEnableDebugFocusTimer] to `false` or delete this file before release
/// if debug shortcuts should be removed completely.
const bool kEnableDebugFocusTimer = kDebugMode;

/// Duration in seconds for the debug-only quick focus test preset.
const int kDebugFocusDurationSeconds = 10;

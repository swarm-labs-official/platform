/// Swarm Platform core business logic library.
///
/// Provides foundational utilities:
/// - [Result] — type-safe Ok/Err result type
/// - [AppLogger] — structured logging via dart:developer
/// - [LocalStorage] — typed shared_preferences wrapper
/// - [AppException] — base exception class
///
/// ```dart
/// import 'package:swarm_core/swarm_core.dart';
/// ```
library swarm_core;

import 'package:swarm_core/swarm_core.dart'
    show AppException, AppLogger, LocalStorage, Result;

export 'src/app_exception.dart';
export 'src/app_logger.dart';
export 'src/local_storage.dart';
export 'src/result.dart';

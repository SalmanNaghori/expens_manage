import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Configures the single application-wide [Talker] instance and global error
/// capture hooks.
///
/// Never log monetary amounts, narrations, account numbers, or file contents
/// in release builds — log only IDs, counts, stages, and error types.
abstract final class TalkerSetup {
  /// Creates the configured [Talker] instance.
  static Talker createTalker() {
    return TalkerFlutter.init(
      settings: TalkerSettings(useConsoleLogs: kDebugMode),
    );
  }

  /// Registers [TalkerBlocObserver] as the global [Bloc.observer] and hooks
  /// [FlutterError.onError] and [PlatformDispatcher.instance.onError].
  static void configureGlobalHandlers(Talker talker) {
    Bloc.observer = TalkerBlocObserver(
      talker: talker,
      settings: const TalkerBlocLoggerSettings(
        printChanges: false,
        printClosings: false,
        printCreations: false,
      ),
    );

    FlutterError.onError = (FlutterErrorDetails details) {
      talker.handle(details.exception, details.stack, 'FlutterError');
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      talker.handle(error, stack, 'PlatformDispatcher');
      return true;
    };
  }

  /// Runs [body] inside [runZonedGuarded] forwarding uncaught zone errors to
  /// [talker].
  static void runGuarded(Talker talker, void Function() body) {
    runZonedGuarded(body, (Object error, StackTrace stack) {
      talker.handle(error, stack, 'UncaughtZoneError');
    });
  }
}

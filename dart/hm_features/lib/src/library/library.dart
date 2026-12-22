/// Feature: library - Book list, State Board textbook map, offline downloads
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'application/library_providers.dart';
export 'presentation/library_screen.dart';

/// Feature: desk_moderation - Moderation Desk: reports, sanctions, appeals
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/moderation_screens.dart';
export 'presentation/feed_screen.dart';

/// Feature: today - Check-in, Today Card, relight queue, lucky game tile, featured game, rank bar
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/today_tab.dart';
export 'presentation/weekly_goals_card.dart';

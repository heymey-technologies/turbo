/// Feature: current_affairs - cards written by staff from official pages
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'application/current_affairs_controller.dart';
export 'presentation/current_affairs_screen.dart';

/// Feature: desk_studio - Studio for staff content editors: bulk upload, long-form editing
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/current_affairs_screen.dart';
export 'presentation/studio_screens.dart';
export 'presentation/question_form.dart';

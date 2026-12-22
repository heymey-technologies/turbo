/// Feature: squad - Squad, chat, Help Requests, Squad Battles, Squad Goal, kind leaderboards
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/squad_tab.dart';
export 'presentation/squads_screens.dart';
export 'application/chats_provider.dart';
export 'presentation/chats_screen.dart';
export 'presentation/join_requests_screen.dart';
export 'presentation/rankings_screen.dart';
export 'presentation/rooms_screens.dart';
export 'application/chat_models.dart';
export 'application/share_opener.dart';
export 'application/squad_chat_controller.dart';
export 'presentation/chat/chat_extras_screens.dart';
export 'presentation/chat/message_bubble.dart'
    show ChatShareCard, ChatBubble, ChatTicks;
export 'presentation/chat/squad_chat_screen.dart';
export 'presentation/chat/squad_icons.dart';
export 'presentation/chat/squad_info_screen.dart';

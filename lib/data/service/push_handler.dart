import 'dart:async';

import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wires FCM into the UI: foreground banner, tap-to-navigate from background / terminated.
class PushHandler {
  PushHandler(this.navigatorKey, this.messengerKey);

  final GlobalKey<NavigatorState> navigatorKey;
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  RemoteMessage? _pending;
  bool _started = false;

  BuildContext? get _ctx => navigatorKey.currentContext;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    FirebaseMessaging.onMessage.listen(_onForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_onTap);
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _onTap(initial);
  }

  /// Called when the user becomes authenticated: replay a tap that arrived before sign-in.
  void flushPending() {
    final m = _pending;
    if (m == null) return;
    _pending = null;
    Future.delayed(const Duration(milliseconds: 900), () => _navigate(m));
  }

  void _onForeground(RemoteMessage m) {
    final ctx = _ctx;
    if (ctx == null || !ctx.mounted) return;
    ctx.read<NotificationsCubit>().load();
    final n = m.notification;
    final title = n?.title ?? (m.data['title'] as String?) ?? 'CampusPulse';
    final body = n?.body ?? (m.data['body'] as String?) ?? '';
    messengerKey.currentState
      ?..hideCurrentMaterialBanner()
      ..showMaterialBanner(MaterialBanner(
        backgroundColor: const Color(0xFFE6F1FB),
        leading: const Icon(Icons.notifications_active, color: Color(0xFFFF6B4A)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (body.isNotEmpty) Text(body, maxLines: 2, overflow: TextOverflow.ellipsis),
        ]),
        actions: [
          TextButton(onPressed: () => messengerKey.currentState?.hideCurrentMaterialBanner(), child: const Text('Dismiss')),
          TextButton(
            onPressed: () {
              messengerKey.currentState?.hideCurrentMaterialBanner();
              _navigate(m);
            },
            child: const Text('View'),
          ),
        ],
      ));
    Future.delayed(const Duration(seconds: 8), () => messengerKey.currentState?.hideCurrentMaterialBanner());
  }

  void _onTap(RemoteMessage m) {
    final ctx = _ctx;
    if (ctx == null || !ctx.mounted || !ctx.read<AuthCubit>().state.isAuthenticated) {
      _pending = m;
      return;
    }
    _navigate(m);
  }

  void _navigate(RemoteMessage m) {
    final ctx = _ctx;
    if (ctx == null || !ctx.mounted) return;
    final type = '${m.data['type'] ?? ''}'.toLowerCase();
    final eventId = int.tryParse('${m.data['eventId'] ?? ''}');
    ctx.read<NotificationsCubit>().load();
    if (type.startsWith('team_')) {
      ctx.read<NavigationCubit>().selectTab(2);
      Navigator.of(ctx).popUntil((r) => r.isFirst);
    } else if (eventId != null) {
      showEventDetailsById(ctx, eventId);
    } else {
      Navigator.of(ctx).pushNamed(RoutesName.notificationsScreen);
    }
  }
}

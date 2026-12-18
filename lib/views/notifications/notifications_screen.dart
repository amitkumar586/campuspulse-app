import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _blue = Color(0xFFFF6B4A);

  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  (IconData, Color) _style(String type) {
    switch (type) {
      case 'NEW_EVENT':
      case 'EVENT_APPROVED':
        return (Icons.auto_awesome_rounded, _blue);
      case 'REGISTERED':
      case 'ATTENDED':
        return (Icons.emoji_events_outlined, const Color(0xFF5B2A86));
      case 'DEADLINE_SOON':
      case 'DEADLINE_1D':
      case 'EVENT_STARTING':
        return (Icons.alarm_rounded, const Color(0xFFDB7A21));
      case 'TEAM_REQUEST':
      case 'TEAM_APPROVED':
      case 'TEAM_DECLINED':
        return (Icons.groups_rounded, const Color(0xFF34866A));
      case 'EVENT_REJECTED':
        return (Icons.block, Colors.red);
      default:
        return (Icons.campaign_outlined, _blue);
    }
  }

  String _ago(DateTime? t) {
    if (t == null) return '';
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} hours ago';
    if (d.inDays < 7) return '${d.inDays} days ago';
    return '${t.day}/${t.month}/${t.year}';
  }

  Future<void> _open(NotificationModel n) async {
    context.read<NotificationsCubit>().markRead(n);
    if (n.eventId != null && !n.type.startsWith('TEAM_')) {
      await showEventDetailsById(context, n.eventId!);
    } else if (n.type.startsWith('TEAM_')) {
      context.read<NavigationCubit>().selectTab(2);
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F3),
        appBar: AppBar(
          title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: const Color(0xFFFFF8F3),
          actions: [
            TextButton(onPressed: () => context.read<NotificationsCubit>().markAllRead(), child: const Text('Mark all read')),
          ],
        ),
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) => RefreshIndicator(
            onRefresh: () => context.read<NotificationsCubit>().load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const Text('Stay in the loop', style: TextStyle(fontSize: 28, letterSpacing: -0.8, fontWeight: FontWeight.w800, color: Color(0xFF2B1B17))),
                const SizedBox(height: 6),
                Text(state.unread == 0 ? 'You are all caught up.' : '${state.unread} unread update${state.unread == 1 ? '' : 's'}.',
                    style: TextStyle(color: const Color(0xFF7A6A64), height: 1.4)),
                const SizedBox(height: 22),
                const Text('RECENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF7A6A64))),
                const SizedBox(height: 10),
                if (state.loading && state.items.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 60), child: Center(child: CircularProgressIndicator())),
                if (state.error != null && state.items.isEmpty) Center(child: Text(state.error!)),
                if (!state.loading && state.error == null && state.items.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 60), child: Center(child: Text('No notifications yet'))),
                ...state.items.map((n) {
                  final (icon, color) = _style(n.type);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _open(n),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: n.unread ? const Color(0xFFFFC9B8) : Colors.white, width: 1.4), boxShadow: kSoftShadow),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(13)),
                            child: Icon(icon, color: color, size: 21)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2B1B17)))),
                            if (n.unread) Container(width: 8, height: 8, decoration: const BoxDecoration(color: _blue, shape: BoxShape.circle)),
                          ]),
                          const SizedBox(height: 5),
                          Text(n.detail, style: TextStyle(fontSize: 13, height: 1.4, color: const Color(0xFF7A6A64))),
                          const SizedBox(height: 8),
                          Text(_ago(n.createdAt), style: TextStyle(fontSize: 11, color: const Color(0xFFA8978F))),
                        ])),
                      ]),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
}

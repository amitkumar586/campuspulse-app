import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/data/model/event_model.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

String _fmt(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

/// Opens the sheet for an event id (e.g. from a notification / push), fetching it first.
Future<void> showEventDetailsById(BuildContext context, int id) async {
  final cubit = context.read<EventsCubit>();
  final s = cubit.state;
  EventModel? e;
  for (final list in [s.events, s.recommended, s.saved, s.registered]) {
    for (final x in list) {
      if (x.id == id) e = x;
    }
  }
  e ??= await cubit.fetch(id);
  if (!context.mounted) return;
  if (e == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This event is no longer available.')));
    return;
  }
  showEventDetails(context, e);
}

/// Bottom sheet with an event's details, registration and save actions.
/// Shared by the Events tab, Home tab and notifications.
void showEventDetails(BuildContext context, EventModel initial) {
  final eventsCubit = context.read<EventsCubit>();
  final messenger = ScaffoldMessenger.of(context);

  EventModel current(EventsState s) {
    for (final list in [s.events, s.recommended, s.saved, s.registered]) {
      for (final x in list) {
        if (x.id == initial.id) return x;
      }
    }
    return initial;
  }

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => BlocBuilder<EventsCubit, EventsState>(
      bloc: eventsCubit,
      builder: (context, state) {
        final event = current(state);
        final attended = eventsCubit.attendedIds.contains(event.id) || event.attended;
        Future<void> run(Future<EventModel?> Function() f, String ok) async {
          final r = await f();
          messenger.showSnackBar(SnackBar(content: Text(r == null ? (eventsCubit.lastError ?? 'Something went wrong') : ok)));
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.category.toUpperCase(),
                    style: const TextStyle(color: Color(0xFFFF6B4A), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
                const SizedBox(height: 7),
                Text(event.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2B1B17))),
                const SizedBox(height: 12),
                Text(
                  event.matchPercent == null
                      ? '${event.mode} opportunity'
                      : '${event.mode} opportunity | ${event.matchPercent}% profile match',
                  style: TextStyle(color: const Color(0xFF7A6A64)),
                ),
                const SizedBox(height: 10),
                _row(Icons.alarm_outlined, '${event.deadlineLabel} (${_fmt(event.deadline)})'),
                if (event.startsAt != null) _row(Icons.event_available_outlined, 'Starts ${_fmt(event.startsAt!)}'),
                if (event.location != null && event.location!.isNotEmpty) _row(Icons.place_outlined, event.location!),
                if (event.difficulty != null) _row(Icons.signal_cellular_alt, event.difficulty!),
                if (event.organizer != null && event.organizer!.isNotEmpty) _row(Icons.apartment_outlined, 'By ${event.organizer}'),
                if (event.description != null && event.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(event.description!, style: TextStyle(height: 1.5, color: const Color(0xFF7A6A64))),
                ],
                if (event.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final tag in event.tags)
                      Chip(
                        label: Text(tag, style: const TextStyle(fontSize: 12)),
                        backgroundColor: const Color(0xFFFFEDE3),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                  ]),
                ],
                const SizedBox(height: 20),
                if (!event.registered)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.how_to_reg_outlined),
                      label: const Text('Register'),
                      onPressed: event.isClosed ? null : () => run(() => eventsCubit.register(event), 'You are registered for ${event.title}.'),
                    ),
                  )
                else ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFE5F4EC), borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.check_circle, color: Color(0xFF34866A), size: 18),
                      const SizedBox(width: 8),
                      Text(attended ? 'Registered and attended' : 'You are registered', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan to check in'),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        Navigator.pushNamed(context, RoutesName.scanScreen, arguments: event.id);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!attended)
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.verified_outlined),
                        label: const Text('I attended'),
                        onPressed: () => run(() => eventsCubit.markAttended(event), 'Marked as attended. Your resume and post generator are updated.'),
                      ),
                    ),
                  if (!attended)
                    TextButton(
                      onPressed: () => run(() => eventsCubit.cancelRegistration(event), 'Registration cancelled.'),
                      child: const Text('Cancel registration', style: TextStyle(color: Colors.red)),
                    ),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    icon: Icon(event.saved ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
                    label: Text(event.saved ? 'Remove from saved' : 'Save opportunity'),
                    onPressed: () => run(() async {
                      final e = await eventsCubit.toggleSave(event);
                      return e == null ? event : null;
                    }, event.saved ? 'Removed from your saved opportunities.' : 'Saved. Find it under Events > Saved.'),
                  ),
                ),
                if (event.registrationUrl != null && event.registrationUrl!.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open registration link'),
                      onPressed: () async {
                        final ok = await launchUrl(Uri.parse(event.registrationUrl!), mode: LaunchMode.externalApplication);
                        if (!ok) messenger.showSnackBar(const SnackBar(content: Text('Could not open the link.')));
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Widget _row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: const Color(0xFFFF6B4A)),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ]),
    );

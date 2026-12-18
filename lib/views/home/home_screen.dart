import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/backend/cubit/student_profile_cubit.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/data/model/event_model.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/services.dart';
/// Dashboard / Home screen for CampusPulse user app.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _greeting() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: BlocBuilder<EventsCubit, EventsState>(
          builder: (context, events) {
            // Saved + recommended, without duplicates, soonest deadline first.
            final tracked = {
              for (final e in [...events.recommended, ...events.saved]) e.id: e,
            }.values.where((e) => e.closesThisWeek).toList()
              ..sort((a, b) => a.deadline.compareTo(b.deadline));
            final interests = context.watch<StudentProfileCubit>().state.interests;

            return RefreshIndicator(
              edgeOffset: 80,
              onRefresh: () async {
                await context.read<EventsCubit>().refreshAll();
                if (context.mounted) await context.read<StudentProfileCubit>().refresh();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  _buildHero(context, tracked.length),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kPagePad, 0, kPagePad, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform.translate(
                          offset: const Offset(0, -28),
                          child: FadeSlideIn(child: _buildStatsRow(saved: events.saved.length, deadlines: tracked.length)),
                        ),
                        const SizedBox(height: 4),
                        SectionHeader(
                          title: 'Recommended for you',
                          subtitle: interests.isEmpty
                              ? 'Add your interests in Profile to get better matches'
                              : 'Matched to your interests in ${interests.take(3).join(', ')}',
                          onSeeAll: () => context.read<NavigationCubit>().selectTab(1),
                        ),
                        const SizedBox(height: 16),
                        ..._buildRecommended(context, events),
                        if (tracked.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const SectionHeader(title: 'Reminders'),
                          const SizedBox(height: 12),
                          _buildReminderCard(
                            '${tracked.first.title}: ${tracked.first.deadlineLabel.replaceFirst('Deadline', 'deadline')}',
                          ),
                        ],
                        const SizedBox(height: 28),
                        const SectionHeader(title: 'Your toolkit', subtitle: 'Everything to plan your next win'),
                        const SizedBox(height: 16),
                        _aiHero(context),
                        const SizedBox(height: 14),
                        _toolGrid(context),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildRecommended(BuildContext context, EventsState events) {
    if (events.recommendedLoading && events.recommended.isEmpty) {
      return const [EventListSkeleton(count: 3)];
    }
    if (events.recommendedError != null && events.recommended.isEmpty) {
      return [
        PremiumCard(
          child: StateMessage(
            icon: Icons.cloud_off_rounded,
            text: events.recommendedError!,
            actionLabel: 'Try again',
            onAction: () => context.read<EventsCubit>().loadRecommended(),
          ),
        ),
      ];
    }
    if (events.recommended.isEmpty) {
      return [
        const PremiumCard(
          child: StateMessage(icon: Icons.explore_outlined, text: 'No recommendations yet. Check back soon.'),
        ),
      ];
    }
    var i = 0;
    return [
      for (final event in events.recommended) ...[
        FadeSlideIn(index: i++, child: _buildEventCard(context, event)),
        const SizedBox(height: 14),
      ],
    ];
  }

  // ---------- Sections ----------

  Widget _buildHero(BuildContext context, int deadlines) {
    final profile = context.watch<StudentProfileCubit>().state;
    final unread = context.watch<NotificationsCubit>().state.unread;
    final initials = profile.name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(kPagePad, top + 16, kPagePad, 56),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFF2453D), AppColors.brand, AppColors.brandLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(right: -90, top: -top - 60, child: _circle(220, 0.07)),
        Positioned(left: -70, bottom: -80, child: _circle(160, 0.06)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
                border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
              ),
              child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_greeting(), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 2),
                Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Colors.white)),
              ]),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => Navigator.pushNamed(context, RoutesName.notificationsScreen),
              borderRadius: BorderRadius.circular(16),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
                ),
                if (unread > 0)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2)),
                      child: Text(unread > 9 ? '9+' : '$unread', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ]),
            ),
          ]),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: Row(children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFFFD166), size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("You're on a roll", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    deadlines == 0
                        ? 'No deadlines this week - a good time to explore.'
                        : '$deadlines ${deadlines == 1 ? 'deadline' : 'deadlines'} this week - stay ahead of them.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w500, height: 1.35),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );

  Widget _buildStatsRow({required int saved, required int deadlines}) {
    return Row(
      children: [
        Expanded(child: _statCard(label: 'Saved', value: saved, icon: Icons.bookmark_rounded, color: AppColors.brand)),
        const SizedBox(width: 14),
        Expanded(child: _statCard(label: 'Due this week', value: deadlines, icon: Icons.timer_rounded, color: AppColors.internship)),
      ],
    );
  }

  Widget _statCard({required String label, required int value, required IconData icon, required Color color}) {
    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 44, filled: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CountUpText(value: value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.1, color: AppColors.ink)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventModel event) {
    return EventCard(
      title: event.title,
      category: event.category,
      typeLabel: event.typeLabel,
      deadlineLabel: event.deadlineLabel,
      timeLeft: event.timeLeft,
      match: event.matchPercent,
      saved: event.saved,
      onTap: () => showEventDetails(context, event),
    );
  }

  Widget _buildReminderCard(String message) {
    return PremiumCard(
      color: const Color(0xFFFFF7E6),
      shadow: const [],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(icon: Icons.notifications_active_rounded, color: AppColors.internship, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(message, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.ink)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiHero(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF6B4A), Color(0xFF5B2A86)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x40FF6B4A), blurRadius: 24, offset: Offset(0, 10))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, RoutesName.assistantScreen),
          child: Stack(children: [
            Positioned(right: -30, top: -30, child: _circle(120, 0.08)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(17)),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Ask CampusPulse AI', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                    SizedBox(height: 3),
                    Text('Find hackathons, workshops and internships in plain language.', style: TextStyle(color: Color(0xDBFFFFFF), fontSize: 12.5, fontWeight: FontWeight.w500, height: 1.35)),
                  ]),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 22),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _toolGrid(BuildContext context) {
    final tools = <(IconData, String, String, Color)>[
      (Icons.route_rounded, 'Career Roadmap', RoutesName.roadmapScreen, AppColors.brand),
      (Icons.track_changes_rounded, 'Skill-gap coach', RoutesName.skillGapScreen, AppColors.hackathon),
      (Icons.qr_code_scanner_rounded, 'Scan to check in', RoutesName.scanScreen, AppColors.workshop),
      (Icons.workspace_premium_rounded, 'My certificates', RoutesName.certificatesScreen, AppColors.internship),
      (Icons.share_rounded, 'Share what you have achieved', RoutesName.postGeneratorScreen, AppColors.success),
    ].map((t) => (t.$1, t.$2, t.$3, t.$4)).toList();
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - 14) / 2;
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final t in tools)
            SizedBox(
              // an odd last tile spans the full row instead of sitting alone at half width
              width: (tools.length.isOdd && identical(t, tools.last)) ? c.maxWidth : w,
              child: PremiumCard(
                onTap: () => Navigator.pushNamed(context, t.$3),
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  height: 92,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconTile(icon: t.$1, color: t.$4, size: 40),
                    Text(t.$2, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, letterSpacing: -0.1, height: 1.25, color: AppColors.ink)),
                  ]),
                ),
              ),
            ),
        ],
      );
    });
  }
}

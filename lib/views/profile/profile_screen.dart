import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/student_profile_cubit.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:flutter/services.dart';

/// Profile screen for CampusPulse user app.
/// Shows user info, quick stats, settings list, and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _primary = AppColors.brand;
  static const _bg = AppColors.bg;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
      backgroundColor: _bg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildBanner(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(kPagePad, 0, kPagePad, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildProfileHeader(context),
          const SizedBox(height: 20),
          BlocBuilder<GrowthCubit, GrowthState>(builder: (context, g) => _buildStatsRow(
            context.watch<EventsCubit>().state.saved.length,
            g.growth?.teams ?? 0,
            g.growth?.attended ?? 0,
          )),
          const SizedBox(height: 20),
          BlocBuilder<GrowthCubit, GrowthState>(builder: (context, g) => _buildGrowth(context, g)),
          const SizedBox(height: 24),
          _sectionLabel('Account'),
          const SizedBox(height: 10),
          _menuGroup([
            _MenuItemData(
              icon: Icons.person_outline,
              label: 'Edit profile',
              onTap: () => _editProfile(context),
            ),
            _MenuItemData(
              icon: Icons.description_outlined,
              label: 'My resume',
              onTap: () => context.read<NavigationCubit>().selectTab(3),
            ),
            _MenuItemData(
              icon: Icons.workspace_premium_outlined,
              label: 'My certificates',
              onTap: () => Navigator.pushNamed(context, RoutesName.certificatesScreen),
            ),
            _MenuItemData(
              icon: Icons.track_changes_outlined,
              label: 'Skill-gap coach',
              onTap: () => Navigator.pushNamed(context, RoutesName.skillGapScreen),
            ),
            _MenuItemData(
              icon: Icons.qr_code_scanner,
              label: 'Scan to check in',
              onTap: () => Navigator.pushNamed(context, RoutesName.scanScreen),
            ),
            _MenuItemData(
              icon: Icons.emoji_events_outlined,
              label: 'Achievements',
              onTap: () {
                context.read<NavigationCubit>().selectTab(3);
                context.read<ResumeFilterCubit>().selectFilter('Achievements');
              },
            ),
          ]),
          const SizedBox(height: 20),
          _sectionLabel('Preferences'),
          const SizedBox(height: 10),
          _menuGroup([
            _MenuItemData(
              icon: Icons.notifications_outlined,
              label: 'Notifications',
              onTap: () => Navigator.pushNamed(context, RoutesName.notificationsScreen),
            ),
            _MenuItemData(
              icon: Icons.tune_rounded,
              label: 'Alert preferences',
              onTap: () => _alertPrefs(context),
            ),
            _MenuItemData(
              icon: Icons.send_to_mobile_outlined,
              label: 'Send test push',
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final msg = await context.read<NotificationsCubit>().testPush();
                messenger.showSnackBar(SnackBar(content: Text(msg)));
              },
            ),
            _MenuItemData(
              icon: Icons.lock_outline,
              label: 'Privacy & security',
              onTap: () => showDialog<void>(context: context, builder: (context) => AlertDialog(title: const Text('Privacy & security'), content: const Text('CampusPulse uses your interests and activity to personalize opportunities.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))])),
            ),
            _MenuItemData(
              icon: Icons.help_outline,
              label: 'Help & support',
              onTap: () => showDialog<void>(context: context, builder: (context) => AlertDialog(title: const Text('Help & support'), content: const Text('For account or opportunity support, contact your campus coordinator.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))])),
            ),
          ]),
          const SizedBox(height: 24),
          _buildLogoutButton(context),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'CampusPulse v1.0.0',
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
            ),
          ),
            ]),
          ),
        ],
      ),
    ));
  }

  Widget _buildBanner(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final name = context.watch<StudentProfileCubit>().state.name;
    final initials = name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
    return Stack(clipBehavior: Clip.none, children: [_bannerBox(context, top), Positioned(left: kPagePad, bottom: -44, child: Container(
      width: 92, height: 92, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brandGradient, border: Border.all(color: Colors.white, width: 4), boxShadow: kSoftShadow),
      child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
    ))]);
  }

  Widget _bannerBox(BuildContext context, double top) {
    return Container(
      height: 124 + top,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFF2453D), AppColors.brand, AppColors.brandLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(children: [
        Positioned(right: -60, top: -60, child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
        Positioned(left: -40, bottom: -70, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.06)))),
        Padding(
          padding: EdgeInsets.fromLTRB(kPagePad, top + 12, 8, 0),
          child: Row(children: [
            const Expanded(child: Text('Profile', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8))),
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (context) => SafeArea(child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  SizedBox(height: 12),
                  ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.notifications_active_outlined), title: Text('Opportunity reminders'), subtitle: Text('Deadline alerts are enabled')),
                  ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.shield_outlined), title: Text('Your data'), subtitle: Text('Your activity personalizes opportunity suggestions')),
                ]),
              )),
            ),
            ),
          ]),
        ),
      ]),
    );
  }

  // ---------- Sections ----------

  Widget _buildProfileHeader(BuildContext context) {
    return BlocBuilder<StudentProfileCubit, ProfileState>(builder: (context, profile) => Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.7, color: AppColors.ink)),
                const SizedBox(height: 4),
                if ((profile.user?.programSummary ?? '').isNotEmpty)
                  Text(profile.user?.programSummary ?? '', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(profile.email, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _editProfile(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
              child: const Icon(Icons.edit_outlined, size: 20, color: _primary),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildStatsRow(int saved, int teams, int attended) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.bookmark_rounded,
            value: '$saved',
            label: 'Saved events',
            color: _primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            icon: Icons.groups_rounded,
            value: '$teams',
            label: 'Teams',
            color: AppColors.internship,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            icon: Icons.emoji_events_rounded,
            value: '$attended',
            label: 'Attended',
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          IconTile(icon: icon, color: color, size: 40, filled: true),
          const SizedBox(height: 10),
          CountUpText(value: int.tryParse(value) ?? 0, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: AppColors.ink, height: 1.1)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: AppColors.ink));
  }

  Widget _menuGroup(List<_MenuItemData> items) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(children: [
                    IconTile(icon: item.icon, size: 36),
                    const SizedBox(width: 14),
                    Expanded(child: Text(item.label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.ink))),
                    const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFFC4B3AA)),
                  ]),
                ),
              ),
              if (!isLast) const Divider(height: 1, indent: 66, endIndent: 16),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        // Revokes the session on the server; the app-level auth listener
        // (main.dart) then clears the data and returns to the login screen.
        onPressed: () => context.read<AuthCubit>().signOut(),
        icon: const Icon(Icons.logout_rounded, size: 19, color: AppColors.danger),
        label: const Text('Log out', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 15)),
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: AppColors.danger.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final cubit = context.read<StudentProfileCubit>();
    final eventsCubit = context.read<EventsCubit>();
    final growthCubit = context.read<GrowthCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final user = cubit.state.user;
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final programController = TextEditingController(text: user?.program ?? '');
    final yearController = TextEditingController(text: user?.studyYear ?? '');
    final interestsController = TextEditingController(text: (user?.interests ?? const []).join(', '));
    final skillsController = TextEditingController(text: (user?.skills ?? const []).join(', '));
    final goalController = TextEditingController(text: user?.careerGoal ?? '');
    final collegeController = TextEditingController(text: user?.college ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Full name')),
            TextField(controller: collegeController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'College')),
            TextField(controller: programController, decoration: const InputDecoration(labelText: 'Program', hintText: 'B.Tech CSE')),
            TextField(controller: yearController, decoration: const InputDecoration(labelText: 'Study year', hintText: '3rd Year')),
            TextField(
              controller: interestsController,
              decoration: const InputDecoration(labelText: 'Interests', hintText: 'AI, design, entrepreneurship', helperText: 'Separate with commas. Used to match opportunities.'),
            ),
            TextField(
              controller: skillsController,
              decoration: const InputDecoration(labelText: 'Skills', hintText: 'Flutter, Python, Figma', helperText: 'Separate with commas. Used for team matching.'),
            ),
            TextField(controller: goalController, decoration: const InputDecoration(labelText: 'Career goal', hintText: 'Mobile developer at a product company')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
        ],
      ),
    );

    if (saved == true) {
      final interests = interestsController.text
          .split(',')
          .map((interest) => interest.trim())
          .where((interest) => interest.isNotEmpty)
          .toList();
      final error = await cubit.update(
        fullName: nameController.text.trim(),
        program: programController.text.trim(),
        studyYear: yearController.text.trim(),
        interests: interests,
        skills: skillsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        careerGoal: goalController.text.trim(),
        college: collegeController.text.trim(),
      );
      // Match percentages depend on interests, so reload the opportunity lists.
      if (error == null) {
        eventsCubit.refreshAll();
        growthCubit.load();
      }
      messenger.showSnackBar(SnackBar(content: Text(error ?? 'Profile updated.')));
    }
    nameController.dispose();
    programController.dispose();
    yearController.dispose();
    interestsController.dispose();
    skillsController.dispose();
    goalController.dispose();
    collegeController.dispose();
  }

  Widget _buildGrowth(BuildContext context, GrowthState state) {
    final g = state.growth;
    if (g == null) {
      return PremiumCard(
        padding: const EdgeInsets.all(18),
        child: state.error != null ? Center(child: Text(state.error!)) : const Column(children: [Shimmer(height: 16, width: 160), SizedBox(height: 14), Shimmer(height: 10), SizedBox(height: 14), Shimmer(height: 48)]),
      );
    }
    final maxMonth = g.last6Months.fold<int>(1, (m, e) => [m, e.registered, e.attended].reduce((a, b) => a > b ? a : b));
    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String monthLabel(String m) {
      final parts = m.split('-');
      final idx = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) - 1 : 0;
      return monthNames[idx.clamp(0, 11)];
    }
    return PremiumCard(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Growth dashboard', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: AppColors.ink))),
          if (g.streakMonths > 0) TintChip(label: '${g.streakMonths}-month streak', color: AppColors.internship, icon: Icons.local_fire_department_rounded),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Profile strength', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
          Text('${g.profileStrength}%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _primary)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: g.profileStrength / 100), duration: const Duration(milliseconds: 900), curve: Curves.easeOutCubic, builder: (context, v, _) => LinearProgressIndicator(value: v, minHeight: 10, backgroundColor: AppColors.brandTint, color: _primary))),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _pill('Registered', g.registered),
          _pill('Attended', g.attended),
          _pill('Posts', g.postsGenerated),
          _pill('Shared', g.postsShared),
        ]),
        if (g.byCategory.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('By category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final e in g.byCategory.entries) TintChip(label: '${e.key}: ${e.value}', color: AppColors.forCategory(e.key))]),
        ],
        const SizedBox(height: 10),
        const Text('Last 6 months', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 96,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final m in g.last6Months)
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(width: 8, height: 4 + 56.0 * m.registered / maxMonth, decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 2),
                    Container(width: 8, height: 4 + 56.0 * m.attended / maxMonth, decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(3))),
                  ]),
                  const SizedBox(height: 4),
                  Text(monthLabel(m.month), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        Row(children: const [
          Icon(Icons.circle, size: 8, color: _primary), SizedBox(width: 4), Text('Registered', style: TextStyle(fontSize: 10)),
          SizedBox(width: 12),
          Icon(Icons.circle, size: 8, color: Colors.green), SizedBox(width: 4), Text('Attended', style: TextStyle(fontSize: 10)),
        ]),
        if (g.milestones.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Milestones', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          for (final m in g.milestones)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              leading: Icon(m.achieved ? Icons.emoji_events : Icons.lock_outline, size: 20, color: m.achieved ? Colors.amber : Colors.grey),
              title: Text(m.title, style: const TextStyle(fontSize: 13)),
              subtitle: Text(m.detail, style: const TextStyle(fontSize: 11)),
            ),
        ],
        if (g.nextSteps.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('Next steps', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          for (final step in g.nextSteps)
            Padding(padding: const EdgeInsets.only(bottom: 3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('- '), Expanded(child: Text(step, style: const TextStyle(fontSize: 12)))])),
        ],
      ]),
    );
  }

  Widget _pill(String label, int value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [Text('$value', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink)), Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted))]),
      );

  Future<void> _alertPrefs(BuildContext context) async {
    final cubit = context.read<StudentProfileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final user = cubit.state.user;
    var deadlines = user?.notifyDeadlines ?? true;
    var newEvents = user?.notifyNewEvents ?? true;
    var days = (user?.reminderDays ?? 3).toDouble();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Alert preferences', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Deadline reminders'), value: deadlines, onChanged: (v) => set(() => deadlines = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('New event alerts'), value: newEvents, onChanged: (v) => set(() => newEvents = v)),
              Text('Remind me ${days.round()} day${days.round() == 1 ? '' : 's'} before a deadline'),
              Slider(value: days, min: 0, max: 14, divisions: 14, label: '${days.round()}', onChanged: (v) => set(() => days = v)),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save preferences'))),
            ]),
          ),
        ),
      ),
    );
    if (ok == true) {
      final err = await cubit.update(notifyDeadlines: deadlines, notifyNewEvents: newEvents, reminderDays: days.round());
      messenger.showSnackBar(SnackBar(content: Text(err ?? 'Alert preferences saved.')));
    }
  }
}

class _MenuItemData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  _MenuItemData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

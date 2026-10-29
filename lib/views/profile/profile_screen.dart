import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/student_profile_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';

/// Profile screen for CampusPulse user app.
/// Shows user info, quick stats, settings list, and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _primary = Color(0xFF185FA5);
  static const _bg = Color(0xFFF7F7F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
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
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildProfileHeader(context),
          const SizedBox(height: 20),
          _buildStatsRow(),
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
        ],
      ),
    );
  }

  // ---------- Sections ----------

  Widget _buildProfileHeader(BuildContext context) {
    return BlocBuilder<StudentProfileCubit, String>(builder: (context, name) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF185FA5), Color(0xFF2C7BC9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              name.split(' ').where((part) => part.isNotEmpty).take(2).map((part) => part[0].toUpperCase()).join(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  'B.Tech CSE | 3rd Year',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 3),
                Text(
                  'simran.gangwar@college.edu',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20, color: _primary),
            onPressed: () => _editProfile(context),
          ),
        ],
      ),
    ));
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.event_available,
            value: '12',
            label: 'Events joined',
            color: _primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            icon: Icons.groups,
            value: '4',
            label: 'Teams',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            icon: Icons.emoji_events,
            value: '2',
            label: 'Wins',
            color: Colors.green,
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.grey[500],
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _menuGroup(List<_MenuItemData> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;
          return Column(
            children: [
              ListTile(
                leading: Icon(item.icon, size: 20, color: _primary),
                title: Text(
                  item.label,
                  style: const TextStyle(fontSize: 13),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Colors.grey,
                ),
                onTap: item.onTap,
                dense: true,
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 52,
                  color: Colors.grey.shade200,
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          context.read<AuthCubit>().signOut();
          Navigator.pushNamedAndRemoveUntil(context, RoutesName.loginScreen, (route) => false);
        },
        icon: const Icon(Icons.logout, size: 18, color: Colors.red),
        label: const Text(
          'Log out',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: BorderSide(color: Colors.red.withOpacity(0.4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final nameController = TextEditingController(text: context.read<StudentProfileCubit>().state);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full name')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      context.read<StudentProfileCubit>().updateName(nameController.text);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated.')));
    }
    nameController.dispose();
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

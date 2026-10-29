import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_pulse/backend/cubit/team_filter_cubit.dart';

/// Simple model for demo purposes.
/// Replace with lib/models/team_model.dart in your real project.
class TeamItem {
  final String eventName;
  final String teamName;
  final int spotsLeft;
  final String lookingFor;
  final int memberCount;
  final bool isMine;

  TeamItem({
    required this.eventName,
    required this.teamName,
    required this.spotsLeft,
    required this.lookingFor,
    required this.memberCount,
    this.isMine = false,
  });
}

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {

  // TODO: replace with data from TeamService.getTeams()
  final List<TeamItem> _teams = [
    TeamItem(
      eventName: 'Smart India Hackathon',
      teamName: 'Team Byte Force',
      spotsLeft: 2,
      lookingFor: 'Backend dev, UI designer',
      memberCount: 3,
    ),
    TeamItem(
      eventName: 'Smart India Hackathon',
      teamName: 'Code Crushers',
      spotsLeft: 1,
      lookingFor: 'ML engineer',
      memberCount: 2,
    ),
    TeamItem(
      eventName: 'UI/UX Design Workshop',
      teamName: 'Pixel Perfect',
      spotsLeft: 4,
      lookingFor: 'Designers of any level',
      memberCount: 1,
      isMine: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: const Text('Teams'),
        backgroundColor: const Color(0xFFF7F7F5),
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.add_circle, color: Color(0xFF185FA5)),
              onPressed: () => _createTeam(context),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTabToggle(),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<TeamFilterCubit, bool>(builder: (context, showMyTeams) {
                final filteredTeams = _teams.where((t) => showMyTeams ? t.isMine : true).toList();
                return filteredTeams.isEmpty
                  ? const Center(child: Text('No teams found'))
                  : ListView.separated(
                      itemCount: filteredTeams.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _buildTeamCard(filteredTeams[index]);
                      },
                    );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabToggle() {
    return BlocBuilder<TeamFilterCubit, bool>(builder: (context, showMyTeams) => Row(
      children: [
        Expanded(child: _tabButton(context, 'Open teams', !showMyTeams)),
        const SizedBox(width: 8),
        Expanded(child: _tabButton(context, 'My teams', showMyTeams)),
      ],
    ));
  }

  Widget _tabButton(BuildContext context, String label, bool isActive) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => context.read<TeamFilterCubit>().showMyTeams(label == 'My teams'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF185FA5) : Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Color _spotsColor(int spots) {
    if (spots <= 1) return Colors.red;
    if (spots <= 2) return Colors.orange;
    return Colors.green;
  }

  Widget _buildTeamCard(TeamItem team) {
    final color = _spotsColor(team.spotsLeft);
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(team.eventName.toUpperCase(), style: const TextStyle(color: Color(0xFF185FA5), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
            const SizedBox(height: 7),
            Text(team.teamName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF172B45))),
            const SizedBox(height: 12),
            Text('Looking for ${team.lookingFor}. ${team.spotsLeft} spots are open.', style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4)),
            const SizedBox(height: 20),
            if (!team.isMine) SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: () { Navigator.pop(sheetContext); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Your request to join ${team.teamName} has been sent.'))); }, child: const Text('Request to join'))),
          ]),
        )),
      ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              team.eventName,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  team.teamName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${team.spotsLeft} spot${team.spotsLeft == 1 ? '' : 's'} left',
                    style: TextStyle(fontSize: 11, color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Looking for: ${team.lookingFor}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAvatarStack(team.memberCount),
                if (!team.isMine)
                  TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Your request to join ${team.teamName} has been sent.'))),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                    ),
                    child: const Text(
                      'Join team',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF185FA5),
                      ),
                    ),
                  )
                else
                  const Text(
                    'You joined',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarStack(int count) {
    final colors = [
      const Color(0xFF185FA5),
      Colors.orange,
      Colors.green,
      Colors.purple,
    ];
    return SizedBox(
      width: 24.0 + (count - 1) * 16,
      height: 24,
      child: Stack(
        children: List.generate(count, (i) {
          return Positioned(
            left: i * 16.0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors[i % colors.length],
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Future<void> _createTeam(BuildContext context) async {
    final teamController = TextEditingController();
    final eventController = TextEditingController();
    final rolesController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create a team'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: teamController, decoration: const InputDecoration(labelText: 'Team name')),
          TextField(controller: eventController, decoration: const InputDecoration(labelText: 'Event')),
          TextField(controller: rolesController, decoration: const InputDecoration(labelText: 'Who are you looking for?')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Create team')),
        ],
      ),
    );
    if (created == true && teamController.text.trim().isNotEmpty && eventController.text.trim().isNotEmpty && mounted) {
      setState(() => _teams.add(TeamItem(
        eventName: eventController.text.trim(),
        teamName: teamController.text.trim(),
        spotsLeft: 4,
        lookingFor: rolesController.text.trim().isEmpty ? 'Open to all members' : rolesController.text.trim(),
        memberCount: 1,
        isMine: true,
      )));
      context.read<TeamFilterCubit>().showMyTeams(true);
    }
    teamController.dispose();
    eventController.dispose();
    rolesController.dispose();
  }
}

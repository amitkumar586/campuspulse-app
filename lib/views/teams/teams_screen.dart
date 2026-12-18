import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/data/model/event_model.dart';
import 'package:flutter/material.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Team Finder: browse open teams per event, get suggestions, create a team,
/// request to join, and (as leader) approve requests / browse matching teammates.
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  static const _primary = Color(0xFFFF6B4A);
  static const _bg = Color(0xFFFFF8F3);
  int? _eventFilter;

  @override
  void initState() {
    super.initState();
    context.read<TeamsCubit>().load();
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<String?> f, String ok) async {
    final err = await f;
    if (mounted) _snack(err ?? ok);
  }

  List<EventModel> _events() {
    final s = context.read<EventsCubit>().state;
    return {for (final e in [...s.registered, ...s.events, ...s.recommended]) e.id: e}.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          title: const Text('Team Finder'),
          backgroundColor: _bg,
          foregroundColor: const Color(0xFF2B1B17),
          actions: [IconButton(tooltip: 'Create team', icon: const Icon(Icons.group_add_outlined), onPressed: _createTeam)],
          bottom: const TabBar(
            labelColor: _primary,
            indicatorColor: _primary,
            tabs: [Tab(text: 'My teams'), Tab(text: 'Find teams'), Tab(text: 'Suggested')],
          ),
        ),
        body: BlocBuilder<TeamsCubit, TeamsState>(
          builder: (context, s) {
            if (s.loading && s.mine.isEmpty && s.browse.isEmpty && s.suggestions.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(children: [
              _list(s.mine, 'You are not in a team yet. Create one or request to join.'),
              Column(children: [
                _eventDropdown(),
                Expanded(child: _list(s.browse, 'No open teams for this event yet. Create the first one.')),
              ]),
              _list(s.suggestions, 'No suggestions right now. Register for events to get matches.'),
            ]);
          },
        ),
      ),
    );
  }

  Widget _eventDropdown() {
    final events = _events();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: DropdownButtonFormField<int?>(
        initialValue: events.any((e) => e.id == _eventFilter) ? _eventFilter : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Event',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
        items: [
          const DropdownMenuItem<int?>(value: null, child: Text('All events')),
          for (final e in events) DropdownMenuItem<int?>(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (v) {
          setState(() => _eventFilter = v);
          context.read<TeamsCubit>().load(eventId: v);
        },
      ),
    );
  }

  Widget _list(List<TeamModel> teams, String empty) => RefreshIndicator(
        onRefresh: () => context.read<TeamsCubit>().load(keepEvent: true),
        child: teams.isEmpty
            ? ListView(children: [const SizedBox(height: 90), Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(empty, textAlign: TextAlign.center)))])
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: teams.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _card(teams[i]),
              ),
      );

  Widget _card(TeamModel t) {
    final cubit = context.read<TeamsCubit>();
    Widget action;
    switch (t.myStatus) {
      case 'LEADER':
        action = FilledButton.icon(onPressed: () => _manage(t), icon: const Icon(Icons.manage_accounts_outlined, size: 18), label: const Text('Manage team'));
      case 'MEMBER':
        action = OutlinedButton(onPressed: () => _run(cubit.leave(t.id), 'You left ${t.name}.'), child: const Text('Leave team'));
      case 'PENDING':
        action = const OutlinedButton(onPressed: null, child: Text('Request sent'));
      default:
        action = FilledButton(
          onPressed: t.spotsLeft <= 0 ? null : () => _run(cubit.join(t.id), 'Request sent to ${t.leaderName}.'),
          child: Text(t.myStatus == 'DECLINED' ? 'Request again' : 'Request to join'),
        );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(t.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          if (t.matchPercent != null && !t.isMember)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFFFEDE3), borderRadius: BorderRadius.circular(6)),
              child: Text('${t.matchPercent}% match', style: const TextStyle(fontSize: 11, color: _primary)),
            ),
        ]),
        const SizedBox(height: 4),
        Text(t.eventTitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        Text('Led by ${t.leaderName} | ${t.memberCount}/${t.maxMembers} members | ${t.spotsLeft} spot${t.spotsLeft == 1 ? '' : 's'} left',
            style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
        if (t.lookingFor.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final s in t.lookingFor)
              Chip(label: Text(s, style: const TextStyle(fontSize: 11)), backgroundColor: const Color(0xFFFFEDE3), side: BorderSide.none, visualDensity: VisualDensity.compact),
          ]),
        ],
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: action),
      ]),
    );
  }

  Future<void> _createTeam() async {
    final cubit = context.read<TeamsCubit>();
    final events = _events().where((e) => !e.isClosed).toList();
    if (events.isEmpty) {
      _snack('No open events available yet.');
      return;
    }
    final name = TextEditingController();
    final skills = TextEditingController();
    var eventId = events.first.id;
    var size = 4;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('Create a team'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Team name')),
              DropdownButtonFormField<int>(
                initialValue: eventId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Event'),
                items: [for (final e in events) DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => set(() => eventId = v ?? eventId),
              ),
              TextField(controller: skills, decoration: const InputDecoration(labelText: 'Skills wanted', hintText: 'Flutter, UI design')),
              const SizedBox(height: 8),
              Row(children: [
                const Text('Team size'),
                const Spacer(),
                IconButton(onPressed: size > 2 ? () => set(() => size--) : null, icon: const Icon(Icons.remove_circle_outline)),
                Text('$size'),
                IconButton(onPressed: size < 20 ? () => set(() => size++) : null, icon: const Icon(Icons.add_circle_outline)),
              ]),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
          ],
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await _run(
        cubit.create(
          name: name.text.trim(),
          eventId: eventId,
          lookingFor: skills.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
          maxMembers: size,
        ),
        'Team created.',
      );
    }
    name.dispose();
    skills.dispose();
  }

  Future<void> _manage(TeamModel t) async {
    final cubit = context.read<TeamsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _ManageSheet(team: t, cubit: cubit),
    );
  }
}

class _ManageSheet extends StatefulWidget {
  const _ManageSheet({required this.team, required this.cubit});
  final TeamModel team;
  final TeamsCubit cubit;

  @override
  State<_ManageSheet> createState() => _ManageSheetState();
}

class _ManageSheetState extends State<_ManageSheet> {
  List<JoinRequestModel> _requests = [];
  List<TeammateModel> _mates = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = widget.cubit.repo;
      final r = await Future.wait([repo.requests(widget.team.id), repo.teammates(widget.team.id)]);
      if (!mounted) return;
      setState(() {
        _requests = (r[0] as List<JoinRequestModel>).where((e) => e.status == 'PENDING').toList();
        _mates = r[1] as List<TeammateModel>;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _decide(JoinRequestModel r, bool approve) async {
    final err = await (approve ? widget.cubit.approve(widget.team.id, r.id) : widget.cubit.reject(widget.team.id, r.id));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? (approve ? '${r.name} joined the team.' : 'Request declined.'))));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.team;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .8),
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          Text(t.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(t.eventTitle, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 14),
          const Text('Members', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final m in t.members) ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.person_outline), title: Text(m.name), subtitle: Text(m.program ?? '')),
          const SizedBox(height: 8),
          const Text('Join requests', style: TextStyle(fontWeight: FontWeight.w700)),
          if (_loading) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
          if (_error != null) Text(_error!),
          if (!_loading && _requests.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('No pending requests.')),
          for (final r in _requests)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('${r.program ?? ''}${r.skills.isEmpty ? '' : ' | ${r.skills.join(', ')}'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Row(children: [
                    TextButton(onPressed: () => _decide(r, false), child: const Text('Decline')),
                    FilledButton(onPressed: () => _decide(r, true), child: const Text('Approve')),
                  ]),
                ]),
              ),
            ),
          const SizedBox(height: 8),
          const Text('Matching teammates', style: TextStyle(fontWeight: FontWeight.w700)),
          if (!_loading && _mates.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('No matching students found.')),
          for (final m in _mates)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_search_outlined),
              title: Text(m.name),
              subtitle: Text('${m.program ?? ''}${m.skills.isEmpty ? '' : '\n${m.skills.join(', ')}'}'),
              trailing: m.matchPercent == null ? null : Text('${m.matchPercent}%', style: const TextStyle(color: Color(0xFFFF6B4A), fontWeight: FontWeight.w700)),
            ),
        ]),
      ),
    );
  }
}

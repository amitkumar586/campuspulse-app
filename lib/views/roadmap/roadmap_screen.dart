import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _primary = Color(0xFFFF6B4A);
const _ink = Color(0xFF2B1B17);
const _green = Color(0xFF34866A);

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _stepDate(DateTime? d) => d == null ? 'Date to be announced' : '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

String? _closesIn(DateTime? d) {
  if (d == null) return null;
  final t = DateTime.now();
  final days = DateTime(d.year, d.month, d.day).difference(DateTime(t.year, t.month, t.day)).inDays;
  if (days < 0) return 'Registration closed';
  if (days == 0) return 'Closes today';
  if (days == 1) return 'Closes in 1 day';
  return 'Closes in $days days';
}

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});
  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  // Event ids the student has unticked in the what-if.
  final Set<int> _off = {};

  @override
  void initState() {
    super.initState();
    context.read<RoadmapCubit>().load();
  }

  Widget _chip(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
      );

  int _pct(RoadmapModel d, Set<String> skills) =>
      d.totalSkills <= 0 ? d.coverageNow : (100 * (d.haveSkills + skills.length) / d.totalSkills).round().clamp(0, 100);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(title: const Text('Career Roadmap')),
      body: BlocBuilder<RoadmapCubit, RoadmapState>(
        builder: (context, s) {
          final d = s.data;
          if (d == null) {
            if (s.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.cloud_off_outlined, size: 40, color: _primary),
                    const SizedBox(height: 10),
                    Text(s.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(onPressed: () => context.read<RoadmapCubit>().load(), icon: const Icon(Icons.refresh), label: const Text('Retry')),
                  ]),
                ),
              );
            }
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Planning your path...', style: TextStyle(fontWeight: FontWeight.w600, color: _ink)),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<RoadmapCubit>().load(),
            child: _content(context, d),
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, RoadmapModel d) {
    final selected = d.steps.where((s) => !_off.contains(s.eventId)).toList();
    final union = <String>{for (final s in selected) ...s.closes};
    final planned = d.steps.isEmpty ? d.coveragePlanned : _pct(d, union);
    // The server sentence describes the full plan; once the student unticks events it must follow the selection.
    final goal = d.goal.isEmpty ? 'your goal' : d.goal;
    final summary = d.steps.isEmpty
        ? d.summary
        : selected.isEmpty
            ? 'No events selected, so your readiness for $goal stays at ${d.coverageNow}%. Tick an event to see what it adds.'
            : 'Attend ${selected.length == 1 ? 'this 1 event' : 'these ${selected.length} events'} and your readiness for $goal rises from ${d.coverageNow}% to $planned%.';

    // Running readiness per selected step, chronologically.
    final after = <int, int>{};
    final running = <String>{};
    for (final s in d.steps) {
      if (_off.contains(s.eventId)) continue;
      running.addAll(s.closes);
      after[s.eventId] = _pct(d, running);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text('YOUR GOAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8, color: const Color(0xFF7A6A64))),
        const SizedBox(height: 4),
        Text(d.goal.isEmpty ? 'Set a career goal in your profile' : d.goal, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _ink)),
        const SizedBox(height: 2),
        Text('Your event path to the goal', style: TextStyle(fontSize: 13, color: const Color(0xFF7A6A64))),
        const SizedBox(height: 14),
        _hero(d, planned, summary),
        if (d.steps.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Untick an event to see what you lose', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: const Color(0xFF7A6A64))),
        ],
        const SizedBox(height: 20),
        if (d.steps.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFFFEDE3), borderRadius: BorderRadius.circular(16)),
            child: const Column(children: [
              Icon(Icons.event_busy_outlined, size: 36, color: _primary),
              SizedBox(height: 8),
              Text('No open events fit your plan yet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 4),
              Text('Check back soon - new events appear all the time.', textAlign: TextAlign.center),
            ]),
          )
        else ...[
          const Text('Your timeline', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          for (var i = 0; i < d.steps.length; i++) _timelineRow(context, d.steps[i], i, i == d.steps.length - 1, after[d.steps[i].eventId]),
        ],
        if (d.selfStudy.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Learn on your own', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          Text('No open event covers these yet.', style: TextStyle(color: const Color(0xFF7A6A64))),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final k in d.selfStudy) _chip(k, const Color(0xFFFFF1D6), const Color(0xFFB26A00)),
          ]),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _hero(RoadmapModel d, int planned, String summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kSoftShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: planned / 100),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => SizedBox(
              width: 92,
              height: 92,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox(width: 92, height: 92, child: CircularProgressIndicator(value: v, strokeWidth: 9, backgroundColor: const Color(0xFFFFEDE3), color: _green)),
                Text('${(v * 100).round()}%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _ink)),
              ]),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(children: [
              _stat('Now', '${d.coverageNow}%', const Color(0xFF7A6A64)),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded, color: _primary)),
              _stat('Planned', '$planned%', _green),
            ]),
          ),
        ]),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(summary, style: TextStyle(height: 1.5, color: const Color(0xFF7A6A64))),
        ],
      ]),
    );
  }

  Widget _stat(String label, String value, Color c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64), fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c)),
      ]);

  Widget _timelineRow(BuildContext context, RoadmapStep s, int index, bool last, int? afterPct) {
    final on = !_off.contains(s.eventId);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 34,
          child: Column(children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: on ? _primary : const Color(0xFFE8D5CA),
              child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
            ),
            if (!last) Expanded(child: Container(width: 2, color: const Color(0xFFF3DCD0))),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 12),
            child: _stepCard(context, s, on, afterPct),
          ),
        ),
      ]),
    );
  }

  Widget _stepCard(BuildContext context, RoadmapStep s, bool on, int? afterPct) {
    final closes = _closesIn(s.deadline);
    return Opacity(
      opacity: on ? 1 : 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showEventDetailsById(context, s.eventId),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.event_outlined, size: 15, color: _primary),
              const SizedBox(width: 6),
              Expanded(child: Text(_stepDate(s.startsAt), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _primary))),
              Switch(value: on, onChanged: (v) => setState(() => v ? _off.remove(s.eventId) : _off.add(s.eventId))),
            ]),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _ink)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  if (s.category.isNotEmpty) _chip(s.category, const Color(0xFFFFEDE3), _primary),
                  if (s.registered) _chip('Registered', const Color(0xFFE5F4EC), const Color(0xFF1E7A4F)),
                ]),
                if (s.organizer != null && s.organizer!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(s.organizer!, style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
                ],
                if (closes != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.alarm_outlined, size: 14, color: _primary),
                    const SizedBox(width: 6),
                    Text(closes, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ],
                if (s.closes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final k in s.closes) _chip(k, const Color(0xFFE5F4EC), const Color(0xFF1E7A4F)),
                  ]),
                ],
                if (afterPct != null) ...[
                  const SizedBox(height: 8),
                  Text('Readiness after this step: $afterPct%', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
                ],
                if (s.clashWith != null && s.clashWith!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFFFF1D6), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFB26A00)),
                      const SizedBox(width: 6),
                      Expanded(child: Text('Clashes with ${s.clashWith}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF8A5200)))),
                    ]),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/views/certificates/certificates_screen.dart' show fmtDate;
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _primary = Color(0xFFFF6B4A);
const _ink = Color(0xFF2B1B17);

class SkillGapScreen extends StatefulWidget {
  const SkillGapScreen({super.key});
  @override
  State<SkillGapScreen> createState() => _SkillGapScreenState();
}

class _SkillGapScreenState extends State<SkillGapScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SkillGapCubit>().load();
  }

  Widget _chip(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skill-gap coach')),
      body: BlocBuilder<SkillGapCubit, SkillGapState>(
        builder: (context, s) {
          final d = s.data;
          if (d == null) {
            if (s.error != null) {
              return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(s.error!),
                OutlinedButton(onPressed: () => context.read<SkillGapCubit>().load(), child: const Text('Try again')),
              ]));
            }
            return const Center(child: CircularProgressIndicator());
          }
          final goalEmpty = d.goal == null || d.goal!.trim().isEmpty;
          return RefreshIndicator(
            onRefresh: () => context.read<SkillGapCubit>().load(),
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
              if (goalEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: const Color(0xFFFFEDE3), borderRadius: BorderRadius.circular(16)),
                  child: const Column(children: [
                    Icon(Icons.flag_outlined, size: 40, color: _primary),
                    SizedBox(height: 8),
                    Text('Set a career goal first', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('Add your career goal in Profile > Edit profile and the coach will show which skills you still need.',
                        textAlign: TextAlign.center),
                  ]),
                )
              else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kSoftShadow),
                  child: Row(children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(alignment: Alignment.center, children: [
                        SizedBox(
                            width: 84,
                            height: 84,
                            child: CircularProgressIndicator(value: d.coverage / 100, strokeWidth: 8, backgroundColor: const Color(0xFFFFEDE3), color: const Color(0xFF34866A))),
                        Text('${d.coverage}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _ink)),
                      ]),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('CAREER GOAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8, color: const Color(0xFF7A6A64))),
                        const SizedBox(height: 4),
                        Text(d.goal!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
                        const SizedBox(height: 4),
                        Text('skills covered', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
                      ]),
                    ),
                  ]),
                ),
                if (d.summary.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(children: [
                    const Text('Coach summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(width: 8),
                    if (d.aiGenerated) _chip('AI', const Color(0xFFEDE7F6), const Color(0xFF5E35B1)),
                  ]),
                  const SizedBox(height: 6),
                  Text(d.summary, style: TextStyle(height: 1.5, color: const Color(0xFF7A6A64))),
                ],
                const SizedBox(height: 20),
                const Text('Skills for this goal', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                for (final k in d.skills)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(k.skill, style: const TextStyle(fontWeight: FontWeight.w700)),
                          if (k.have && k.source != null && k.source!.isNotEmpty)
                            Text(k.source!, style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
                        ]),
                      ),
                      k.have ? _chip('You have this', const Color(0xFFE5F4EC), const Color(0xFF1E7A4F)) : _chip('Gap', const Color(0xFFFFF1D6), const Color(0xFFB26A00)),
                    ]),
                  ),
                const SizedBox(height: 16),
                const Text('Events that close your gaps', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                if (d.events.isEmpty) Text('No matching events right now.', style: TextStyle(color: const Color(0xFF7A6A64))),
                for (final e in d.events) _eventCard(context, e),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _primary, minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.pushNamed(context, RoutesName.roadmapScreen),
                  icon: const Icon(Icons.route_outlined),
                  label: const Text('See my roadmap'),
                ),
                const SizedBox(height: 16),
              ],
            ]),
          );
        },
      ),
    );
  }

  Widget _eventCard(BuildContext context, GapEvent e) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showEventDetailsById(context, e.eventId),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.category.toUpperCase(), style: const TextStyle(color: _primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
          const SizedBox(height: 4),
          Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: _ink)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final k in e.closes) _chip('Closes: $k', const Color(0xFFFFF1D6), const Color(0xFFB26A00)),
          ]),
          if (e.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(e.reason, style: TextStyle(height: 1.4, color: const Color(0xFF7A6A64))),
          ],
          if (e.deadline != null) ...[
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.alarm_outlined, size: 16, color: _primary),
              const SizedBox(width: 6),
              Text('Deadline ${fmtDate(e.deadline)}', style: const TextStyle(fontSize: 12)),
            ]),
          ],
        ]),
      ),
    );
  }
}

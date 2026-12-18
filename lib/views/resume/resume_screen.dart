import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:flutter/material.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Resume / portfolio: items the student added, plus achievement bullets
/// generated from the events they attended.
class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  static const _primary = Color(0xFFFF6B4A);
  static const _bg = Color(0xFFFFF8F3);

  static const _filters = ['All', 'Projects', 'Experience', 'Achievements', 'Certifications'];
  static const _filterTypes = {
    'Projects': 'PROJECT',
    'Experience': 'EXPERIENCE',
    'Achievements': 'ACHIEVEMENT',
    'Certifications': 'CERTIFICATION',
  };

  @override
  void initState() {
    super.initState();
    context.read<ContentCubit>().load();
  }

  void _snack(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(title: const Text('Resume'), backgroundColor: _bg, elevation: 0, foregroundColor: const Color(0xFF2B1B17)),
      floatingActionButton: FloatingActionButton(backgroundColor: _primary, onPressed: _addItem, child: const Icon(Icons.add)),
      body: BlocBuilder<ContentCubit, ContentState>(
        builder: (context, s) {
          final bullets = s.resume.achievements;
          return RefreshIndicator(
            onRefresh: () => context.read<ContentCubit>().load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              children: [
                _completion(s.resume),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: _actionCard(
                      icon: Icons.auto_awesome_outlined,
                      label: s.generating ? 'Generating...' : 'Generate bullets',
                      onTap: s.generating
                          ? () {}
                          : () async {
                              final err = await context.read<ContentCubit>().generateAchievements();
                              if (mounted) _snack(err ?? 'Achievement bullets updated from your attended events.');
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _actionCard(icon: Icons.share_outlined, label: 'LinkedIn post', onTap: () => Navigator.pushNamed(context, RoutesName.postGeneratorScreen))),
                ]),
                const SizedBox(height: 22),
                const Text('Achievement bullets', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Generated from events you attended. Copy them into your resume.', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
                const SizedBox(height: 10),
                if (bullets.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text('Mark an event as attended, then tap Generate bullets.', style: TextStyle(color: Colors.grey[600])),
                  ),
                for (final b in bullets) _bulletCard(b),
                const SizedBox(height: 22),
                const Text('Your items', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _filterChips(),
                const SizedBox(height: 14),
                BlocBuilder<ResumeFilterCubit, String>(builder: (context, filter) {
                  final type = _filterTypes[filter];
                  final items = type == null ? s.resume.items : s.resume.items.where((i) => i.type == type).toList();
                  if (s.loading && s.resume.items.isEmpty) return const Center(child: CircularProgressIndicator());
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Center(child: Text(s.error ?? 'No items in this category yet', style: TextStyle(fontSize: 13, color: Colors.grey[500]))),
                    );
                  }
                  return Column(children: [for (final i in items) Padding(padding: const EdgeInsets.only(bottom: 10), child: _itemCard(i))]);
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _completion(ResumeModel r) {
    final kinds = r.items.map((e) => e.type).toSet().length;
    final progress = ((kinds * 15) + (r.achievements.length.clamp(0, 4) * 10)).clamp(0, 100) / 100;
    final hint = r.items.isEmpty
        ? 'Add your education, projects and experience to get started.'
        : (r.achievements.isEmpty ? 'Generate achievement bullets from events you attended.' : 'Add a certification to strengthen your resume.');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF6B4A), Color(0xFFFF8A3D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Resume completeness', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          Text('${(progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation<Color>(Colors.white)),
        ),
        const SizedBox(height: 10),
        Text(hint, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
      ]),
    );
  }

  Widget _actionCard({required IconData icon, required String label, required VoidCallback onTap}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: _primary),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
          ]),
        ),
      );

  Widget _bulletCard(PostModel b) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(b.eventTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
            _aiChip(b.aiGenerated),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_rounded, size: 18, color: _primary),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: b.content));
                _snack('Bullet copied.');
              },
            ),
          ]),
          SelectableText(b.content, style: const TextStyle(fontSize: 13, height: 1.45)),
        ]),
      );

  Widget _filterChips() => BlocBuilder<ResumeFilterCubit, String>(
        builder: (context, selected) => SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = _filters[i];
              final isSel = f == selected;
              return ChoiceChip(
                label: Text(f),
                selected: isSel,
                onSelected: (_) => context.read<ResumeFilterCubit>().selectFilter(f),
                selectedColor: _primary,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(fontSize: 12, color: isSel ? Colors.white : Colors.grey[700]),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
              );
            },
          ),
        ),
      );

  Widget _itemCard(ResumeItemModel item) {
    final meta = _typeMeta(item.type);
    final range = [item.startDate, item.endDate ?? 'Present'].whereType<String>().join(' - ');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: meta.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)),
          child: Icon(meta.icon, size: 20, color: meta.color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            if (item.description != null && item.description!.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(item.description!, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
            const SizedBox(height: 6),
            Text(range, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ]),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.delete_outline, size: 19, color: Colors.grey),
          onPressed: () async {
            final err = await context.read<ContentCubit>().deleteItem(item.id);
            if (mounted && err != null) _snack(err);
          },
        ),
      ]),
    );
  }

  Widget _aiChip(bool ai) => Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: ai ? const Color(0xFFEFE6F7) : const Color(0xFFF3E6DD), borderRadius: BorderRadius.circular(6)),
        child: Text(ai ? 'AI generated' : 'Template', style: TextStyle(fontSize: 10, color: ai ? const Color(0xFF5B2A86) : Color(0xFF7A6A64))),
      );

  ({IconData icon, Color color}) _typeMeta(String type) => switch (type) {
        'PROJECT' => (icon: Icons.code, color: _primary),
        'EXPERIENCE' => (icon: Icons.work_outline, color: AppColors.internship),
        'ACHIEVEMENT' => (icon: Icons.emoji_events_outlined, color: Colors.green),
        'CERTIFICATION' => (icon: Icons.verified_outlined, color: Colors.purple),
        _ => (icon: Icons.school_outlined, color: Colors.teal),
      };

  Future<void> _addItem() async {
    final cubit = context.read<ContentCubit>();
    final title = TextEditingController();
    final detail = TextEditingController();
    final start = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    var type = 'PROJECT';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('Add to your resume'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const ['EDUCATION', 'EXPERIENCE', 'PROJECT', 'ACHIEVEMENT', 'CERTIFICATION']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t[0] + t.substring(1).toLowerCase())))
                    .toList(),
                onChanged: (v) => set(() => type = v ?? type),
              ),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: detail, decoration: const InputDecoration(labelText: 'What did you do?'), maxLines: 2),
              TextField(controller: start, decoration: const InputDecoration(labelText: 'Start date', hintText: 'YYYY-MM-DD')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add item')),
          ],
        ),
      ),
    );
    if (ok == true && title.text.trim().isNotEmpty) {
      final err = await cubit.addItem(type: type, title: title.text.trim(), description: detail.text.trim(), startDate: start.text.trim());
      if (mounted) _snack(err ?? 'Added to your resume.');
    }
    title.dispose();
    detail.dispose();
    start.dispose();
  }
}

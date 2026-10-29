import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';

/// Simple model for demo purposes.
/// Replace with lib/models/resume_item_model.dart in your real project.
class ResumeItem {
  final String title;
  final String subtitle;
  final String dateRange;
  final ResumeItemType type;

  ResumeItem({
    required this.title,
    required this.subtitle,
    required this.dateRange,
    required this.type,
  });
}

enum ResumeItemType { project, experience, achievement, certification }

/// Resume / portfolio screen for CampusPulse user app.
/// Shows a completeness meter, quick actions, and a categorized
/// timeline of resume items pulled from the user's event/team activity.
class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  static const _primary = Color(0xFF185FA5);
  static const _bg = Color(0xFFF7F7F5);

  final List<String> _filters = const [
    'All',
    'Projects',
    'Experience',
    'Achievements',
    'Certifications',
  ];

  // TODO: replace with data from ResumeService.getItems()
  final List<ResumeItem> _items = [
    ResumeItem(
      title: 'Smart India Hackathon - Finalist',
      subtitle: 'Built an AI-based campus assistant with Team Byte Force',
      dateRange: 'Jul 2026',
      type: ResumeItemType.achievement,
    ),
    ResumeItem(
      title: 'CampusPulse App',
      subtitle: 'Flutter + Bloc event discovery app for college students',
      dateRange: 'Apr 2026 - Present',
      type: ResumeItemType.project,
    ),
    ResumeItem(
      title: 'UI/UX Design Workshop Volunteer',
      subtitle: 'Assisted facilitators and mentored first-year participants',
      dateRange: 'Mar 2026',
      type: ResumeItemType.experience,
    ),
    ResumeItem(
      title: 'Google UX Design Certificate',
      subtitle: 'Coursera | Completed all 7 courses',
      dateRange: 'Jan 2026',
      type: ResumeItemType.certification,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Resume'),
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Export as PDF',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF export will be available when resume data is connected.')));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primary,
        onPressed: () {
          _addResumeItem(context);
        },
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildCompletionCard(),
          const SizedBox(height: 20),
          _buildQuickActions(),
          const SizedBox(height: 24),
          const Text(
            'Your items',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _buildFilterChips(),
          const SizedBox(height: 14),
          BlocBuilder<ResumeFilterCubit, String>(builder: (context, selectedFilter) {
            final filterTypes = {
              'Projects': ResumeItemType.project,
              'Experience': ResumeItemType.experience,
              'Achievements': ResumeItemType.achievement,
              'Certifications': ResumeItemType.certification,
            };
            final filteredItems = selectedFilter == 'All' ? _items : _items.where((item) => item.type == filterTypes[selectedFilter]).toList();
            return filteredItems.isEmpty
                ? _buildEmptyState()
                : Column(children: filteredItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildResumeCard(item),
                  )).toList());
          }),
        ],
      ),
    );
  }

  // ---------- Sections ----------

  Widget _buildCompletionCard() {
    const double progress = 0.7;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF185FA5), Color(0xFF2C7BC9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Resume completeness',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '70%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Add a certification to unlock a stronger match score.',
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _actionCard(
            icon: Icons.upload_file_outlined,
            label: 'Upload PDF',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF upload will be available when storage is connected.'))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionCard(
            icon: Icons.auto_awesome_outlined,
            label: 'LinkedIn post',
            onTap: () => Navigator.pushNamed(context, RoutesName.postGeneratorScreen),
          ),
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: _primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return BlocBuilder<ResumeFilterCubit, String>(builder: (context, selectedFilter) => SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = filter == selectedFilter;
          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (_) => context.read<ResumeFilterCubit>().selectFilter(filter),
            selectedColor: _primary,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide.none,
            ),
          );
        },
      ),
    ));
  }

  Widget _buildResumeCard(ResumeItem item) {
    final meta = _typeMeta(item.type);
    return InkWell(
      onTap: () => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.type.name.toUpperCase(), style: const TextStyle(color: _primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
          const SizedBox(height: 8),
          Text(item.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF172B45))),
          const SizedBox(height: 8),
          Text(item.subtitle, style: TextStyle(color: Colors.blueGrey.shade600, height: 1.45)),
          const SizedBox(height: 12),
          Text(item.dateRange, style: TextStyle(color: Colors.blueGrey.shade400)),
        ]),
      ))),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: meta.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(meta.icon, size: 20, color: meta.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.dateRange,
                    style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Colors.grey[350]),
          const SizedBox(height: 10),
          Text(
            'No items in this category yet',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  ({IconData icon, Color color}) _typeMeta(ResumeItemType type) {
    switch (type) {
      case ResumeItemType.project:
        return (icon: Icons.code, color: _primary);
      case ResumeItemType.experience:
        return (icon: Icons.work_outline, color: Colors.orange);
      case ResumeItemType.achievement:
        return (icon: Icons.emoji_events_outlined, color: Colors.green);
      case ResumeItemType.certification:
        return (icon: Icons.verified_outlined, color: Colors.purple);
    }
  }

  Future<void> _addResumeItem(BuildContext context) async {
    final titleController = TextEditingController();
    final detailController = TextEditingController();
    final added = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Add to your resume'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
        TextField(controller: detailController, decoration: const InputDecoration(labelText: 'What did you do?'), maxLines: 2),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Add item')),
      ],
    ));
    if (added == true && titleController.text.trim().isNotEmpty && mounted) {
      setState(() => _items.insert(0, ResumeItem(
        title: titleController.text.trim(),
        subtitle: detailController.text.trim().isEmpty ? 'Added to your CampusPulse profile' : detailController.text.trim(),
        dateRange: 'Oct 2026',
        type: ResumeItemType.project,
      )));
      context.read<ResumeFilterCubit>().selectFilter('All');
    }
    titleController.dispose();
    detailController.dispose();
  }
}

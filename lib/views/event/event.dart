import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_pulse/backend/cubit/event_filter_cubit.dart';

/// Simple model for demo purposes.
/// Replace with lib/models/event_model.dart in your real project.
class EventItem {
  final String title;
  final String category;
  final String mode;
  final int match;
  final String deadline;

  EventItem({
    required this.title,
    required this.category,
    required this.mode,
    required this.match,
    required this.deadline,
  });
}

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Hackathon',
    'Workshop',
    'Internship',
  ];

  // TODO: replace with data from EventService.getEvents()
  final List<EventItem> _events = [
    EventItem(
      title: 'Smart India Hackathon',
      category: 'Hackathon',
      mode: 'Online',
      match: 96,
      deadline: 'Deadline in 3 days',
    ),
    EventItem(
      title: 'UI/UX Design Workshop',
      category: 'Workshop',
      mode: 'Campus',
      match: 88,
      deadline: 'Deadline in 6 days',
    ),
    EventItem(
      title: 'Summer Internship Fair',
      category: 'Internship',
      mode: 'Campus',
      match: 74,
      deadline: 'Deadline in 10 days',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: const Text('Events'),
        backgroundColor: const Color(0xFFF7F7F5),
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 14),
            _buildCategoryChips(),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<EventFilterCubit, EventFilterState>(
                builder: (context, filter) {
                  final filteredEvents = _events.where((event) {
                    final categoryMatches = filter.category == 'All' || event.category == filter.category;
                    return categoryMatches && event.title.toLowerCase().contains(filter.query.toLowerCase());
                  }).toList();
                  return filteredEvents.isEmpty
                  ? const Center(child: Text('No events found'))
                  : ListView.separated(
                      itemCount: filteredEvents.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final event = filteredEvents[index];
                        return _buildEventCard(event);
                      },
                    );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: context.read<EventFilterCubit>().search,
        decoration: const InputDecoration(
          hintText: 'Search events...',
          prefixIcon: Icon(Icons.search, size: 20),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return BlocBuilder<EventFilterCubit, EventFilterState>(builder: (context, filter) => SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == filter.category;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (_) => context.read<EventFilterCubit>().selectCategory(category),
            selectedColor: const Color(0xFF185FA5),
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

  Widget _buildEventCard(EventItem event) {
    return InkWell(
      onTap: () => _showEventDetails(context, event),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${event.category} | ${event.mode}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F1FB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${event.match}% match',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF185FA5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  event.deadline,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEventDetails(BuildContext context, EventItem event) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.category.toUpperCase(), style: const TextStyle(color: Color(0xFF185FA5), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
            const SizedBox(height: 7),
            Text(event.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF172B45))),
            const SizedBox(height: 12),
            Text('${event.mode} opportunity | ${event.match}% profile match', style: TextStyle(color: Colors.blueGrey.shade600)),
            const SizedBox(height: 8),
            Row(children: [const Icon(Icons.alarm_outlined, size: 18, color: Color(0xFF185FA5)), const SizedBox(width: 8), Text(event.deadline)]),
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: () { Navigator.pop(sheetContext); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Interest saved. We will remind you before the deadline.'))); }, child: const Text('Save opportunity'))),
          ]),
        ),
      ),
    );
  }
}

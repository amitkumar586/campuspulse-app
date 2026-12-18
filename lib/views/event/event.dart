import 'dart:async';

import 'package:campus_pulse/backend/cubit/event_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:campus_pulse/data/model/event_model.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  final List<String> _categories = [
    'All',
    'Hackathon',
    'Workshop',
    'Internship',
    EventsCubit.savedCategory,
  ];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(kPagePad, 16, kPagePad, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(title: 'Events', subtitle: 'Hackathons, workshops and internships for you'),
              const SizedBox(height: 18),
              _buildSearchBar(),
              const SizedBox(height: 14),
              _buildCategoryChips(),
              const SizedBox(height: 16),
              Expanded(child: _buildList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return BlocBuilder<EventsCubit, EventsState>(
      builder: (context, state) {
        if (state.loading && state.events.isEmpty) {
          return const SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: EventListSkeleton(count: 5));
        }
        if (state.error != null && state.events.isEmpty) {
          return _message(state.error!, retry: true);
        }
        final filter = context.read<EventFilterCubit>().state;
        final isSaved = filter.category == EventsCubit.savedCategory;
        return RefreshIndicator(
          onRefresh: () => context.read<EventsCubit>().refreshAll(),
          child: state.events.isEmpty
              ? ListView(children: [
                  const SizedBox(height: 60),
                  StateMessage(
                    icon: isSaved ? Icons.bookmark_border_rounded : Icons.search_off_rounded,
                    text: isSaved ? 'No saved opportunities yet' : 'No events found',
                  ),
                ])
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  itemCount: state.events.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) => FadeSlideIn(index: index, child: _buildEventCard(state.events[index])),
                ),
        );
      },
    );
  }

  Widget _message(String text, {bool retry = false}) => StateMessage(
        icon: Icons.cloud_off_rounded,
        text: text,
        actionLabel: retry ? 'Try again' : null,
        onAction: retry ? () => context.read<EventsCubit>().loadEvents() : null,
      );

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: kSoftShadow,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Search events...',
          prefixIcon: const Icon(Icons.search_rounded, size: 22, color: AppColors.muted),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          suffixIcon: BlocBuilder<EventsCubit, EventsState>(
            buildWhen: (a, b) => false,
            builder: (context, _) => IconButton(
              tooltip: 'Filters',
              icon: Icon(Icons.tune_rounded,
                  color: context.read<EventsCubit>().hasAdvancedFilters ? AppColors.brand : AppColors.muted),
              onPressed: _openFilters,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openFilters() async {
    final cubit = context.read<EventsCubit>();
    var mode = cubit.mode;
    var difficulty = cubit.difficulty;
    final loc = TextEditingController(text: cubit.location);
    final skill = TextEditingController(text: cubit.skill);
    Widget chips(String label, List<String> options, String value, void Function(String) on, StateSetter set) =>
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          Wrap(spacing: 8, children: [
            for (final o in options)
              ChoiceChip(label: Text(o), selected: value == o, onSelected: (_) => set(() => on(o))),
          ]),
          const SizedBox(height: 10),
        ]);
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(child: Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              chips('Mode', ['All', 'Online', 'Campus', 'Hybrid'], mode, (v) => mode = v, set),
              chips('Difficulty', ['All', 'Beginner', 'Intermediate', 'Advanced'], difficulty, (v) => difficulty = v, set),
              TextField(controller: loc, decoration: const InputDecoration(labelText: 'Location', hintText: 'Delhi, Pune...')),
              TextField(controller: skill, decoration: const InputDecoration(labelText: 'Skill', hintText: 'Python, Figma...')),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: () {
                          mode = 'All';
                          difficulty = 'All';
                          loc.clear();
                          skill.clear();
                          Navigator.pop(ctx, true);
                        },
                        child: const Text('Clear'))),
                const SizedBox(width: 12),
                Expanded(child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apply'))),
              ]),
            ]),
          ),
        )),
      ),
    );
    if (apply == true) {
      await cubit.setFilters(mode: mode, difficulty: difficulty, location: loc.text.trim(), skill: skill.text.trim());
      if (mounted) setState(() {});
    }
    loc.dispose();
    skill.dispose();
  }

  void _onSearchChanged(String query) {
    context.read<EventFilterCubit>().search(query);
    // Wait for a pause in typing before asking the server.
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final filter = context.read<EventFilterCubit>().state;
      context.read<EventsCubit>().loadEvents(category: filter.category, query: filter.query);
    });
  }

  Widget _buildCategoryChips() {
    return BlocBuilder<EventFilterCubit, EventFilterState>(builder: (context, filter) => SizedBox(
      height: 52,
      child: ListView.separated(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == filter.category;
          final color = category == 'All' || category == EventsCubit.savedCategory ? AppColors.brand : AppColors.forCategory(category);
          return GestureDetector(
            onTap: () {
              context.read<EventFilterCubit>().selectCategory(category);
              context.read<EventsCubit>().loadEvents(category: category, query: filter.query);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.white,
                borderRadius: BorderRadius.circular(17),
                boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))] : kSoftShadow,
              ),
              child: Text(
                category,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : AppColors.muted),
              ),
            ),
          );
        },
      ),
    ));
  }

  Widget _buildEventCard(EventModel event) {
    return EventCard(
      title: event.title,
      category: event.category,
      typeLabel: event.typeLabel,
      deadlineLabel: event.deadlineLabel,
      timeLeft: event.timeLeft,
      match: event.matchPercent,
      saved: event.saved,
      registered: event.registered,
      location: event.location,
      onTap: () => showEventDetails(context, event),
    );
  }
}

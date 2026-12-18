import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/views/event/event_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _primary = Color(0xFFFF6B4A);
const _ink = Color(0xFF2B1B17);

const _welcome = 'Hi! I am CampusPulse AI. Ask me about hackathons, workshops, internships and deadlines in plain language, and I will find matching events for you.';
const _suggestions = ['ML hackathons this month', 'Beginner workshops', 'Internships in Noida', 'What closes this week?'];

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final cubit = context.read<ChatCubit>();
    if (text.trim().isEmpty || cubit.state.waiting) return;
    _ctrl.clear();
    cubit.send(text);
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  Widget _chip(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(title: const Text('Ask CampusPulse AI')),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listener: (_, _) => _toBottom(),
              builder: (context, s) {
                final waiting = s.waiting;
                return ListView(
                  controller: _scroll,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(16),
                  children: [
                    _bubble(const ChatMessage(fromStudent: false, text: _welcome), context),
                    if (s.messages.isEmpty || !waiting) _suggestionChips(),
                    for (final m in s.messages) _bubble(m, context),
                    if (waiting) const _Typing(),
                  ],
                );
              },
            ),
          ),
          _inputBar(),
        ]),
      ),
    );
  }

  Widget _suggestionChips() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, s) => Wrap(spacing: 8, runSpacing: 8, children: [
            for (final q in _suggestions)
              ActionChip(
                label: Text(q, style: const TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600)),
                backgroundColor: const Color(0xFFFFEDE3),
                side: const BorderSide(color: Color(0xFFF3DCD0)),
                onPressed: s.waiting ? null : () => _send(q),
              ),
          ]),
        ),
      );

  Widget _bubble(ChatMessage m, BuildContext context) {
    final me = m.fromStudent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: me ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: me ? null : Colors.white, gradient: me ? AppColors.brandGradient : null,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(me ? 16 : 4),
                bottomRight: Radius.circular(me ? 4 : 16),
              ),
              boxShadow: me ? null : kSoftShadow,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!me && m.ai) ...[
                _chip('AI', const Color(0xFFEDE7F6), const Color(0xFF5E35B1)),
                const SizedBox(height: 6),
              ],
              Text(m.text, style: TextStyle(height: 1.45, color: me ? Colors.white : _ink)),
              if (m.isError && m.retryText != null)
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                  onPressed: () => context.read<ChatCubit>().send(m.retryText!),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                ),
            ]),
          ),
        ),
        if (!me && m.events.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final e in m.events) _eventCard(context, e),
        ],
      ]),
    );
  }

  String? _closes(DateTime? d) {
    if (d == null) return null;
    final today = DateTime.now();
    final days = DateTime(d.year, d.month, d.day).difference(DateTime(today.year, today.month, today.day)).inDays;
    if (days < 0) return 'Closed';
    if (days == 0) return 'Closes today';
    if (days == 1) return 'Closes in 1 day';
    return 'Closes in $days days';
  }

  Widget _eventCard(BuildContext context, ChatEvent e) {
    final mode = e.mode ?? '';
    final loc = e.location ?? '';
    final where = [
      if (mode.isNotEmpty) mode[0].toUpperCase() + mode.substring(1).toLowerCase(),
      if (loc.isNotEmpty && loc.toLowerCase() != mode.toLowerCase()) loc,
    ].join(' · ');
    final closes = _closes(e.deadline);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showEventDetailsById(context, e.id),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: kSoftShadow),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (e.category.isNotEmpty) _chip(e.category, const Color(0xFFFFEDE3), _primary),
              const Spacer(),
              if (e.registered) _chip('Registered', const Color(0xFFE5F4EC), const Color(0xFF1E7A4F)),
            ]),
            const SizedBox(height: 6),
            Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: _ink)),
            if (where.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(where, style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
            ],
            if (closes != null) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.alarm_outlined, size: 14, color: _primary),
                const SizedBox(width: 6),
                Text(closes, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFF3DCD0)))),
      child: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, s) => Row(children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              textInputAction: TextInputAction.send,
              minLines: 1,
              maxLines: 3,
              onSubmitted: _send,
              decoration: InputDecoration(
                hintText: 'Ask about events...',
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFFFEDE3),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: _primary),
            onPressed: s.waiting ? null : () => _send(_ctrl.text),
            icon: const Icon(Icons.send_rounded, size: 20),
          ),
        ]),
      ),
    );
  }
}

class _Typing extends StatefulWidget {
  const _Typing();
  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kSoftShadow),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _primary.withValues(alpha: 0.25 + 0.75 * (((_c.value * 3 - i) % 3) < 1 ? 1 - ((_c.value * 3 - i) % 3) : 0)),
                ),
              ),
            const SizedBox(width: 6),
            Text('thinking...', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
          ]),
        ),
      ),
    );
  }
}

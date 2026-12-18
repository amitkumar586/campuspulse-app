import 'package:campus_pulse/configuration/component/premium.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// LinkedIn post generator: pick a registered/attended event, tone, role and notes.
class PostGeneratorScreen extends StatefulWidget {
  const PostGeneratorScreen({super.key});

  @override
  State<PostGeneratorScreen> createState() => _PostGeneratorScreenState();
}

class _PostGeneratorScreenState extends State<PostGeneratorScreen> {
  static const _blue = Color(0xFFFF6B4A);
  static const _tones = {'professional': 'Professional', 'enthusiastic': 'Enthusiastic', 'concise': 'Concise'};
  int? _eventId;
  String _tone = 'professional';
  final _role = TextEditingController();
  final _notes = TextEditingController();
  PostModel? _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    context.read<EventsCubit>().loadRegistered();
  }

  @override
  void dispose() {
    _role.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _snack(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _generate() async {
    if (_eventId == null) return _snack('Pick an event first.');
    setState(() => _busy = true);
    final r = await context.read<ContentCubit>().generatePost(eventId: _eventId!, tone: _tone, role: _role.text, notes: _notes.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = r.post ?? _result;
    });
    if (r.error != null) _snack(r.error!);
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventsCubit>().state.registered;
    final selected = events.any((e) => e.id == _eventId) ? _eventId : null;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(title: const Text('LinkedIn post', style: TextStyle(fontWeight: FontWeight.w700)), backgroundColor: const Color(0xFFFFF8F3)),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [_blue, Color(0xFFFF8A3D)]), borderRadius: BorderRadius.circular(22)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
            SizedBox(height: 14),
            Text('Turn your experience into a story.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 21, height: 1.2)),
            SizedBox(height: 6),
            Text('Generate an editable post from an event you took part in.', style: TextStyle(color: Colors.white70, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('Choose an experience', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2B1B17))),
        const SizedBox(height: 8),
        if (events.isEmpty)
          Text('Register for an event first, then come back here.', style: TextStyle(color: const Color(0xFF7A6A64)))
        else
          DropdownButtonFormField<int>(
            initialValue: selected,
            isExpanded: true,
            hint: const Text('Select an event'),
            items: events.map((e) => DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) => setState(() => _eventId = v),
            decoration: _dec(),
          ),
        const SizedBox(height: 18),
        const Text('Pick a tone', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2B1B17))),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final e in _tones.entries)
            ChoiceChip(label: Text(e.value), selected: _tone == e.key, onSelected: (_) => setState(() => _tone = e.key), selectedColor: const Color(0xFFFFEDE3)),
        ]),
        const SizedBox(height: 18),
        TextField(controller: _role, decoration: _dec().copyWith(labelText: 'Your role (optional)', hintText: 'Team lead, participant...')),
        const SizedBox(height: 12),
        TextField(controller: _notes, maxLines: 3, decoration: _dec().copyWith(labelText: 'Notes (optional)', hintText: 'What did you build or learn?')),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: _busy ? null : _generate,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome_rounded),
            label: Text(_busy ? 'Writing your post...' : 'Generate my post'),
          ),
        ),
        const SizedBox(height: 20),
        if (_result != null) _resultCard(_result!),
      ]),
    );
  }

  InputDecoration _dec() => InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none));

  Widget _resultCard(PostModel p) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: kSoftShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Your draft', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2B1B17)))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: p.aiGenerated ? const Color(0xFFEFE6F7) : const Color(0xFFF3E6DD), borderRadius: BorderRadius.circular(6)),
              child: Text(p.aiGenerated ? 'AI generated' : 'Template', style: TextStyle(fontSize: 11, color: p.aiGenerated ? const Color(0xFF5B2A86) : Color(0xFF7A6A64))),
            ),
          ]),
          const Divider(height: 20),
          SelectableText(p.content, style: const TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF2B1B17))),
          const SizedBox(height: 12),
          Text('Review details and add your own specifics before posting.', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: p.content));
                  _snack('Post copied. Paste it into LinkedIn.');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                icon: Icon(p.shared ? Icons.check : Icons.share_outlined, size: 18),
                label: Text(p.shared ? 'Shared' : 'Share'),
                onPressed: p.shared
                    ? null
                    : () async {
                        await Clipboard.setData(ClipboardData(text: p.content));
                        if (!mounted) return;
                        await context.read<ContentCubit>().markShared(p);
                        if (!mounted) return;
                        setState(() => _result = PostModel(id: p.id, eventId: p.eventId, eventTitle: p.eventTitle, type: p.type, tone: p.tone, content: p.content, shared: true, aiGenerated: p.aiGenerated));
                        _snack('Copied to clipboard and marked as shared. Paste it into LinkedIn.');
                      },
              ),
            ),
          ]),
        ]),
      );
}

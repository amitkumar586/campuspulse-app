import 'package:campus_pulse/backend/cubit/linkedin_draft_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PostGeneratorScreen extends StatefulWidget {
  const PostGeneratorScreen({super.key});

  @override
  State<PostGeneratorScreen> createState() => _PostGeneratorScreenState();
}

class _PostGeneratorScreenState extends State<PostGeneratorScreen> {
  static const _blue = Color(0xFF185FA5);
  static const _events = ['Smart India Hackathon', 'UI/UX Design Workshop', 'Summer Internship Fair'];
  String _event = _events.first;
  String _tone = 'Natural';

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => LinkedInDraftCubit(),
        child: Builder(builder: (context) => Scaffold(
              backgroundColor: const Color(0xFFF5F8FC),
              appBar: AppBar(title: const Text('LinkedIn post', style: TextStyle(fontWeight: FontWeight.w700)), backgroundColor: const Color(0xFFF5F8FC)),
              body: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [_blue, Color(0xFF347EC0)]), borderRadius: BorderRadius.circular(22)),
                  child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
                    SizedBox(height: 14),
                    Text('Turn your experience into a story.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 21, height: 1.2)),
                    SizedBox(height: 6),
                    Text('Start with an editable draft based on your campus activity.', style: TextStyle(color: Colors.white70, height: 1.4)),
                  ]),
                ),
                const SizedBox(height: 22),
                const Text('Choose an experience', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF172B45))),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _event,
                  items: _events.map((event) => DropdownMenuItem(value: event, child: Text(event, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (value) => setState(() => _event = value ?? _event),
                  decoration: InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                ),
                const SizedBox(height: 18),
                const Text('Pick a tone', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF172B45))),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: ['Natural', 'Confident', 'Grateful'].map((tone) => ChoiceChip(label: Text(tone), selected: _tone == tone, onSelected: (_) => setState(() => _tone = tone), selectedColor: const Color(0xFFDCEBFA))).toList()),
                const SizedBox(height: 20),
                SizedBox(height: 50, child: FilledButton.icon(onPressed: () => context.read<LinkedInDraftCubit>().createDraft(event: _event, tone: _tone), icon: const Icon(Icons.auto_awesome_rounded), label: const Text('Create my draft'), style: FilledButton.styleFrom(backgroundColor: _blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
                const SizedBox(height: 20),
                BlocBuilder<LinkedInDraftCubit, String>(builder: (context, draft) {
                  if (draft.isEmpty) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE4EBF3))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [const Expanded(child: Text('Your draft', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF172B45)))), IconButton(tooltip: 'Copy draft', onPressed: () { Clipboard.setData(ClipboardData(text: draft)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Draft copied to clipboard.'))); }, icon: const Icon(Icons.copy_rounded, size: 19, color: _blue))]),
                      const Divider(height: 20),
                      SelectableText(draft, style: const TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF35465C))),
                      const SizedBox(height: 12),
                      Text('Review details and add your own specifics before posting.', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500)),
                    ]),
                  );
                }),
              ]),
            )),
      );
}

import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/views/certificates/certificates_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const _primary = Color(0xFFFF6B4A);

/// Parses `campuspulse://checkin?e=<id>&t=<token>`. Returns null if not that shape.
({int eventId, String token})? parseCheckinPayload(String raw) {
  final u = Uri.tryParse(raw.trim());
  if (u == null || u.scheme != 'campuspulse') return null;
  final e = int.tryParse(u.queryParameters['e'] ?? '');
  final t = u.queryParameters['t'];
  if (e == null || t == null || t.isEmpty) return null;
  return (eventId: e, token: t);
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, this.eventId});
  final int? eventId;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  final _manual = TextEditingController();
  int? _eventId;
  bool _busy = false;
  CertificateModel? _result;

  @override
  void initState() {
    super.initState();
    _eventId = widget.eventId;
  }

  @override
  void dispose() {
    _controller.dispose();
    _manual.dispose();
    super.dispose();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit(String raw) async {
    if (_busy) return;
    final parsed = parseCheckinPayload(raw);
    final int? eventId = parsed?.eventId ?? _eventId;
    final token = parsed?.token ?? raw.trim();
    if (token.isEmpty) return _snack('Enter or scan a check-in code.');
    if (eventId == null) return _snack('Pick the event you are checking in to.');
    setState(() => _busy = true);
    final events = context.read<EventsCubit>();
    final notifs = context.read<NotificationsCubit>();
    final r = await context.read<CertificatesCubit>().checkIn(eventId, token);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.cert == null) {
      _snack(r.error ?? 'Check-in failed');
      return;
    }
    notifs.load();
    events.loadRegistered();
    setState(() => _result = r.cert);
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) return _success(_result!);
    final registered = context.watch<EventsCubit>().state.registered;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan to check in')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 300,
            child: MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                for (final b in capture.barcodes) {
                  final v = b.rawValue;
                  if (v != null && parseCheckinPayload(v) != null) {
                    _submit(v);
                    break;
                  }
                }
              },
              errorBuilder: (context, error) => Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    error.errorCode == MobileScannerErrorCode.permissionDenied
                        ? 'Camera permission is needed to scan. Allow it in Settings, or enter the code below.'
                        : 'Camera unavailable. Enter the code below instead.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Point the camera at the QR code shown at the event.', textAlign: TextAlign.center, style: TextStyle(color: const Color(0xFF7A6A64))),
        const SizedBox(height: 22),
        const Text('Enter code manually', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 10),
        if (widget.eventId == null)
          DropdownButtonFormField<int>(
            initialValue: registered.any((e) => e.id == _eventId) ? _eventId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Event', border: OutlineInputBorder()),
            items: [for (final e in registered) DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setState(() => _eventId = v),
          )
        else
          Text('Event: ${registered.where((e) => e.id == widget.eventId).map((e) => e.title).firstOrNull ?? '#${widget.eventId}'}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: _manual,
          decoration: const InputDecoration(
              labelText: 'Token or full QR text', hintText: 'campuspulse://checkin?e=..&t=..', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: _busy ? null : () => _submit(_manual.text),
            child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Check in'),
          ),
        ),
      ]),
    );
  }

  Widget _success(CertificateModel c) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checked in')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('\u{1F389}', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          const Text("You're checked in!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF2B1B17))),
          const SizedBox(height: 8),
          Text(c.eventTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE0C068), width: 1.4)),
            child: Column(children: [
              const Icon(Icons.workspace_premium, color: Color(0xFFC9A227), size: 40),
              const Text('Certificate earned', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              SelectableText(c.code, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800, fontSize: 16, color: _primary)),
            ]),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => CertificateDetailScreen(cert: c))),
              child: const Text('View certificate'),
            ),
          ),
          TextButton(onPressed: () => Navigator.pushReplacementNamed(context, RoutesName.certificatesScreen), child: const Text('Go to My certificates')),
        ]),
      ),
    );
  }
}

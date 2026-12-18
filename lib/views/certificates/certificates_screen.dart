import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _primary = Color(0xFFFF6B4A);
const _ink = Color(0xFF2B1B17);

String fmtDate(DateTime? d) {
  if (d == null) return '';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

Future<void> copyVerifyLink(BuildContext context, CertificateModel c, {bool share = false}) async {
  final text = share
      ? 'I earned a certificate for ${c.eventTitle} on CampusPulse. Verify it: ${c.verifyUrl}'
      : c.verifyUrl;
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(share ? 'Share text copied to clipboard.' : 'Verify link copied.')));
  }
}

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My certificates')),
      body: BlocBuilder<CertificatesCubit, CertificatesState>(
        builder: (context, s) {
          if (s.loading && s.items.isEmpty) return const Center(child: CircularProgressIndicator());
          if (s.error != null && s.items.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(s.error!),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => context.read<CertificatesCubit>().load(), child: const Text('Try again')),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<CertificatesCubit>().load(),
            child: s.items.isEmpty
                ? ListView(children: [
                    const SizedBox(height: 120),
                    const Icon(Icons.workspace_premium_outlined, size: 64, color: _primary),
                    const SizedBox(height: 12),
                    const Center(child: Text('No certificates yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink))),
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Scan the QR code at an event you registered for to check in and earn a certificate.',
                          textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF7A6A64))),
                    ),
                  ])
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: s.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final c = s.items[i];
                      return GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CertificateDetailScreen(cert: c))),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE0C068), width: 1.4),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              const Icon(Icons.workspace_premium, color: Color(0xFFC9A227)),
                              const SizedBox(width: 6),
                              Text(c.category.toUpperCase(), style: const TextStyle(color: _primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
                            ]),
                            const SizedBox(height: 8),
                            Text(c.eventTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
                            const SizedBox(height: 4),
                            Text('${c.organizer} | ${fmtDate(c.eventDate)}', style: TextStyle(color: const Color(0xFF7A6A64), fontSize: 12)),
                            const SizedBox(height: 8),
                            Text('Awarded to ${c.holderName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(c.code, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, color: _primary)),
                            const SizedBox(height: 6),
                            Row(children: [
                              TextButton.icon(
                                  onPressed: () => copyVerifyLink(context, c),
                                  icon: const Icon(Icons.link, size: 18),
                                  label: const Text('Copy verify link')),
                              TextButton.icon(
                                  onPressed: () => copyVerifyLink(context, c, share: true),
                                  icon: const Icon(Icons.share_outlined, size: 18),
                                  label: const Text('Share')),
                            ]),
                          ]),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

class CertificateDetailScreen extends StatelessWidget {
  const CertificateDetailScreen({super.key, required this.cert});
  final CertificateModel cert;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFC9A227);
    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(6)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            color: const Color(0xFFFFFDF5),
            child: Column(children: [
              const Icon(Icons.workspace_premium, size: 56, color: gold),
              const SizedBox(height: 6),
              const Text('CERTIFICATE OF ATTENDANCE', textAlign: TextAlign.center, style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800, color: _primary, fontSize: 14)),
              const SizedBox(height: 22),
              Text('This is proud to certify that', style: TextStyle(color: const Color(0xFF7A6A64))),
              const SizedBox(height: 8),
              Text(cert.holderName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontStyle: FontStyle.italic, fontWeight: FontWeight.w800, color: _ink)),
              if (cert.college.isNotEmpty) Text(cert.college, textAlign: TextAlign.center, style: TextStyle(color: const Color(0xFF7A6A64))),
              const SizedBox(height: 16),
              Text('attended', style: TextStyle(color: const Color(0xFF7A6A64))),
              const SizedBox(height: 6),
              Text(cert.eventTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 6),
              Text('${cert.category} | ${fmtDate(cert.eventDate)}', style: TextStyle(color: const Color(0xFF7A6A64))),
              Text('Organised by ${cert.organizer}', style: TextStyle(color: const Color(0xFF7A6A64))),
              const SizedBox(height: 22),
              const Divider(),
              Text('Certificate ID', style: TextStyle(fontSize: 11, color: const Color(0xFF7A6A64))),
              SelectableText(cert.code, style: const TextStyle(fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.w800, color: _primary)),
              const SizedBox(height: 8),
              Text('Issued ${fmtDate(cert.issuedAt)}', style: TextStyle(fontSize: 12, color: const Color(0xFF7A6A64))),
              const SizedBox(height: 8),
              SelectableText(cert.verifyUrl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: _primary)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
            onPressed: () => copyVerifyLink(context, cert),
            icon: const Icon(Icons.link),
            label: const Text('Copy verify link')),
        const SizedBox(height: 8),
        OutlinedButton.icon(
            onPressed: () => copyVerifyLink(context, cert, share: true),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share')),
      ]),
    );
  }
}

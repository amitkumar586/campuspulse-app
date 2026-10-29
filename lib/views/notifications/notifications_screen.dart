import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _blue = Color(0xFF185FA5);
  static const _items = <({IconData icon, Color color, String title, String detail, String time, bool unread})>[
    (icon: Icons.alarm_rounded, color: Color(0xFFDB7A21), title: 'Deadline coming up', detail: 'Smart India Hackathon registration closes in 3 days.', time: '2 hours ago', unread: true),
    (icon: Icons.auto_awesome_rounded, color: Color(0xFF185FA5), title: 'Picked for you', detail: 'A new opportunity matches your interest in product design.', time: 'Yesterday', unread: true),
    (icon: Icons.groups_rounded, color: Color(0xFF34866A), title: 'Team update', detail: 'Pixel Perfect is looking for one more designer.', time: 'Yesterday', unread: false),
    (icon: Icons.emoji_events_outlined, color: Color(0xFF8857A8), title: 'Achievement unlocked', detail: 'Your workshop participation is now on your profile.', time: 'Mon, 10:24 AM', unread: false),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        appBar: AppBar(
          title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: const Color(0xFFF5F8FC),
          actions: [TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You are all caught up.'))), child: const Text('Mark all read'))],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            const Text('Stay in the loop', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF172B45))),
            const SizedBox(height: 6),
            Text('Important updates about opportunities and your activity.', style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4)),
            const SizedBox(height: 22),
            const Text('RECENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: Colors.blueGrey)),
            const SizedBox(height: 10),
            ..._items.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: item.unread ? const Color(0xFFDCEAF8) : Colors.white)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 42, height: 42, decoration: BoxDecoration(color: item.color.withOpacity(.1), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: item.color, size: 21)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF172B45)))), if (item.unread) Container(width: 7, height: 7, decoration: const BoxDecoration(color: _blue, shape: BoxShape.circle))]),
                      const SizedBox(height: 5),
                      Text(item.detail, style: TextStyle(fontSize: 13, height: 1.4, color: Colors.blueGrey.shade600)),
                      const SizedBox(height: 8),
                      Text(item.time, style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade400)),
                    ])),
                  ]),
                )),
          ],
        ),
      );
}

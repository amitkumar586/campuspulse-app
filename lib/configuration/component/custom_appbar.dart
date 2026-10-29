import 'package:flutter/material.dart';

/// Reusable CampusPulse app bar: greeting + name on the left,
/// a notification bell (with optional unread dot) on the right.
///
/// IMPORTANT: this must implement PreferredSizeWidget and override
/// preferredSize, or Scaffold's `appBar:` slot will render it at
/// zero height (i.e. invisible) — that's the most common reason a
/// custom app bar "doesn't show".
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String greeting;
  final String userName;
  final VoidCallback? onNotificationTap;
  final bool showNotificationDot;
  final Color backgroundColor;
  final List<Widget>? trailingActions;

  const CustomAppBar({
    super.key,
    required this.greeting,
    required this.userName,
    this.onNotificationTap,
    this.showNotificationDot = true,
    this.backgroundColor = const Color(0xFFF7F7F5),
    this.trailingActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                if (trailingActions != null) ...trailingActions!,
                GestureDetector(
                  onTap: onNotificationTap,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFE6F1FB),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Color(0xFF185FA5),
                        ),
                      ),
                      if (showNotificationDot)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // REQUIRED override — without this the app bar has no height.
  @override
  Size get preferredSize => const Size.fromHeight(72);
}
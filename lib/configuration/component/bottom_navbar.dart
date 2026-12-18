import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

/// Height of the floating bar including its margin (use as bottom padding in scrollables).
const double kNavBarSpace = 96;

/// Floating pill-style bottom navigation bound to [NavigationCubit].
class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({super.key});

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.event_outlined, activeIcon: Icons.event_rounded, label: 'Events'),
    _NavItem(icon: Icons.groups_outlined, activeIcon: Icons.groups_rounded, label: 'Teams'),
    _NavItem(icon: Icons.description_outlined, activeIcon: Icons.description_rounded, label: 'Resume'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(builder: (context, selected) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 68,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(color: Color(0x1F2B1B17), blurRadius: 30, offset: Offset(0, 10)),
                BoxShadow(color: Color(0x0F2B1B17), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              children: List.generate(_items.length, (index) {
                final isSelected = index == selected;
                final item = _items[index];
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 104 : (MediaQuery.sizeOf(context).width - 32 - 12 - 104) / 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => context.read<NavigationCubit>().selectTab(index),
                    child: AnimatedContainer(
                      clipBehavior: Clip.hardEdge,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandTint : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isSelected ? item.activeIcon : item.icon, size: 23, color: isSelected ? AppColors.brand : const Color(0xFFB3A39B)),
                          if (isSelected)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 5),
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  softWrap: false,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.brand),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
    });
  }
}

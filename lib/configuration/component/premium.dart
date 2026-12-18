import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:flutter/material.dart';

const kPagePad = 20.0;

const List<BoxShadow> kSoftShadow = [
  BoxShadow(color: Color(0x0F2B1B17), blurRadius: 24, offset: Offset(0, 8)),
  BoxShadow(color: Color(0x082B1B17), blurRadius: 4, offset: Offset(0, 1)),
];

/// White rounded surface with layered soft shadow and tap-scale feedback.
class PremiumCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final List<BoxShadow>? shadow;

  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.gradient,
    this.radius = 20,
    this.shadow,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    final card = AnimatedScale(
      scale: _down ? 0.975 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: widget.gradient == null ? widget.color : null,
          gradient: widget.gradient,
          borderRadius: r,
          boxShadow: widget.shadow ?? kSoftShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: r,
            onTap: widget.onTap,
            onHighlightChanged: widget.onTap == null ? null : (v) => setState(() => _down = v),
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
    return card;
  }
}

/// Rounded tinted tile holding an icon.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final bool filled;
  const IconTile({super.key, required this.icon, this.color = AppColors.brand, this.size = 44, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? null : color.withValues(alpha: 0.12),
        gradient: filled ? LinearGradient(colors: [color, Color.lerp(color, Colors.white, 0.28)!], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: filled ? Colors.white : color, size: size * 0.5),
    );
  }
}

/// Small tinted pill label.
class TintChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const TintChip({super.key, required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 5)],
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color))),
      ]),
    );
  }
}

/// Big screen title with optional subtitle (used on tab screens).
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const PageHeader({super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -1, color: AppColors.ink, height: 1.1)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.muted)),
          ],
        ]),
      ),
      ?trailing,
    ]);
  }
}

/// Section title + muted subtitle + optional "See all".
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onSeeAll;
  const SectionHeader({super.key, required this.title, this.subtitle, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: AppColors.ink)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.muted)),
          ],
        ]),
      ),
      if (onSeeAll != null)
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.only(left: 12),
            alignment: Alignment.center,
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Text('See all', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brand)),
              SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.brand),
            ]),
          ),
        ),
    ]);
  }
}

/// Staggered fade + slide-in on first build.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final i = index.clamp(0, 8);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + i * 40),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
      ),
      child: child,
    );
  }
}

/// Number that counts up when first shown.
class CountUpText extends StatelessWidget {
  final int value;
  final TextStyle style;
  final String suffix;
  const CountUpText({super.key, required this.value, required this.style, this.suffix = ''});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(value), // a new value restarts the count-up instead of being ignored
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${v.round()}$suffix', style: style),
    );
  }
}

/// Shimmering placeholder block.
class Shimmer extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  const Shimmer({super.key, this.width, required this.height, this.radius = 12});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(-1.5 + _c.value * 3, 0),
            end: Alignment(-0.5 + _c.value * 3, 0),
            colors: const [Color(0xFFF3E6DD), Color(0xFFFBF3ED), Color(0xFFF3E6DD)],
          ),
        ),
      ),
    );
  }
}

/// Skeleton for an event card.
class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        const Shimmer(width: 48, height: 48, radius: 15),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Shimmer(height: 14, width: 180),
            SizedBox(height: 10),
            Shimmer(height: 11, width: 120),
            SizedBox(height: 14),
            Shimmer(height: 22, width: 100, radius: 8),
          ]),
        ),
      ]),
    );
  }
}

class EventListSkeleton extends StatelessWidget {
  final int count;
  const EventListSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < count; i++) ...[const EventCardSkeleton(), const SizedBox(height: 14)],
      ]);
}

/// Primary gradient button (52px, radius 14).
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const GradientButton({super.key, required this.label, required this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x33FF6B4A), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPressed,
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 19), const SizedBox(width: 8)],
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular match-percentage badge.
class MatchBadge extends StatelessWidget {
  final int percent;
  const MatchBadge({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(alignment: Alignment.center, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent / 100),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(value: v, strokeWidth: 3.5, backgroundColor: AppColors.brandTint, color: AppColors.brand, strokeCap: StrokeCap.round),
          ),
        ),
        Text('$percent%', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.brand)),
      ]),
    );
  }
}

/// Deadline pill coloured by urgency.
class DeadlineChip extends StatelessWidget {
  final String label;
  final Duration timeLeft;
  const DeadlineChip({super.key, required this.label, required this.timeLeft});

  @override
  Widget build(BuildContext context) {
    final Color c = timeLeft <= const Duration(days: 3)
        ? AppColors.danger
        : (timeLeft <= const Duration(days: 7) ? const Color(0xFFB45309) : AppColors.muted);
    return TintChip(label: label, color: c, icon: Icons.schedule_rounded);
  }
}

/// Shared event card used on Home and Events.
class EventCard extends StatelessWidget {
  final String title;
  final String category;
  final String typeLabel;
  final String deadlineLabel;
  final Duration timeLeft;
  final int? match;
  final bool saved;
  final bool registered;
  final String? location;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.title,
    required this.category,
    required this.typeLabel,
    required this.deadlineLabel,
    required this.timeLeft,
    required this.onTap,
    this.match,
    this.saved = false,
    this.registered = false,
    this.location,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forCategory(category);
    return PremiumCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(icon: AppColors.iconForCategory(category), color: color, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2, height: 1.25, color: AppColors.ink)),
              const SizedBox(height: 4),
              Text(typeLabel.replaceAll(' | ', '  •  '), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ]),
          ),
          if (saved) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.bookmark_rounded, size: 20, color: AppColors.brand)),
          if (match != null) Padding(padding: const EdgeInsets.only(left: 8), child: MatchBadge(percent: match!)),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          DeadlineChip(label: deadlineLabel, timeLeft: timeLeft),
          if (location != null && location!.isNotEmpty) TintChip(label: location!, color: AppColors.muted, icon: Icons.place_outlined),
          if (registered) const TintChip(label: 'Registered', color: AppColors.success, icon: Icons.check_circle_rounded),
        ]),
      ]),
    );
  }
}

/// Friendly empty / error state.
class StateMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  const StateMessage({super.key, required this.icon, required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          IconTile(icon: icon, size: 64),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted, height: 1.4)),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}

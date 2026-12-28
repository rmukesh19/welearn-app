import 'package:flutter/material.dart';
import '../theme/welearn_theme.dart';
import 'welearn_animations.dart';

enum WeLearnButtonVariant { primary, secondary, outline, night, dangerOutline }

class WeLearnButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final WeLearnButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final Widget? leading;
  final double height;

  const WeLearnButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WeLearnButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.leading,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !loading;
    Color bg;
    Color fg;
    BorderSide? side;

    switch (variant) {
      case WeLearnButtonVariant.primary:
        bg = isEnabled ? context.wlAction : context.wlSoftFill;
        fg = isEnabled ? context.wlOnAction : context.wlSecondary;
        break;
      case WeLearnButtonVariant.secondary:
        bg = context.wlSoftFill;
        fg = isEnabled ? context.wlAction : context.wlSecondary;
        break;
      case WeLearnButtonVariant.outline:
        bg = context.wlSurface;
        fg = isEnabled ? context.wlText : context.wlSecondary;
        side = BorderSide(color: context.wlBorder);
        break;
      case WeLearnButtonVariant.night:
        bg = WeLearnColors.night;
        fg = Colors.white;
        break;
      case WeLearnButtonVariant.dangerOutline:
        bg = context.wlSurface;
        fg = context.wlError;
        side = BorderSide(color: context.wlBorder);
        break;
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          side: side ?? BorderSide.none,
        ),
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(WeLearnRadii.control),
          child: Center(
            child: loading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Saving',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: fg),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 10),
                      ] else if (icon != null) ...[
                        Icon(icon, size: 18, color: fg),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: fg),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class WeLearnCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final Border? border;

  const WeLearnCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.wlSurface,
        borderRadius: BorderRadius.circular(WeLearnRadii.card),
        border: border ??
            (context.isDark ? Border.all(color: context.wlBorder.withValues(alpha: 0.6)) : null),
        boxShadow: context.isDark
            ? null
            : [
                BoxShadow(
                  color: WeLearnColors.night.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return WeLearnTapScale(onTap: onTap, child: content);
  }
}

class WeLearnChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const WeLearnChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (context.isDark ? Colors.white : WeLearnColors.night)
        : context.wlSoftFill;
    final fg = selected
        ? (context.isDark ? WeLearnColors.night : Colors.white)
        : context.wlText;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(WeLearnRadii.chip),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(WeLearnRadii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class WeLearnProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  const WeLearnProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) => LinearProgressIndicator(
          value: animatedValue,
          minHeight: height,
          backgroundColor: trackColor ?? context.wlSoftFill,
          valueColor: AlwaysStoppedAnimation<Color>(color ?? context.wlAction),
        ),
      ),
    );
  }
}

class WeLearnCircularProgress extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget? child;

  const WeLearnCircularProgress({
    super.key,
    required this.value,
    this.size = 44,
    this.strokeWidth = 4.5,
    this.color,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 620),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) => CircularProgressIndicator(
              value: animatedValue,
              strokeWidth: strokeWidth,
              backgroundColor: context.wlSoftFill,
              valueColor:
                  AlwaysStoppedAnimation<Color>(color ?? context.wlAction),
              strokeCap: StrokeCap.round,
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

class WeLearnAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color bg;
  final Color fg;

  const WeLearnAvatar({
    super.key,
    required this.initials,
    this.size = 40,
    this.bg = WeLearnColors.coral,
    this.fg = WeLearnColors.night,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.wlSoftFill,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

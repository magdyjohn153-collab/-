import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';

void triggerHaptic({bool strong = false}) {
  if (!AppStore.instance.hapticsEnabled) return;
  if (strong) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}

void showRewardFeedback(
  BuildContext context,
  String message, {
  List<AchievementDef> unlocked = const [],
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
  if (unlocked.isNotEmpty) {
    final first = unlocked.first;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${first.icon} إنجاز جديد مع ${AppStore.instance.nickname}!'),
        content: Text(
          'فتحت شارة "${first.title}"\n${first.description}\n\nالمكافأة: +${first.rewardCoins} Coins و +${first.rewardXp} XP',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('عاش يا بطل!'),
          ),
        ],
      ),
    );
  }
}

class FuturisticBackdrop extends StatelessWidget {
  final Widget child;
  const FuturisticBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: p.bg),
        ),
        Positioned(
          top: -90,
          right: -70,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.accent.withValues(alpha: 0.24),
                    p.accent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -110,
          left: -80,
          child: IgnorePointer(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.secondaryAccent.withValues(alpha: 0.18),
                    p.secondaryAccent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _CyberGridPainter(
                color: Colors.white.withValues(alpha: 0.025),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _CyberGridPainter extends CustomPainter {
  final Color color;
  _CyberGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 1;
    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_CyberGridPainter old) => old.color != color;
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Gradient? gradient;
  final bool blur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.borderColor,
    this.gradient,
    this.blur = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient ??
            LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                p.panel.withValues(alpha: 0.80),
                p.panelAlt.withValues(alpha: 0.48),
              ],
            ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? p.border,
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    if (!blur) return box;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: box,
      ),
    );
  }
}

class AppLogoOrb extends StatelessWidget {
  final double size;
  const AppLogoOrb({super.key, this.size = 110});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size + 16,
      height: size + 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            p.accent.withValues(alpha: 0.35),
            p.secondaryAccent.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(color: p.accent.withValues(alpha: 0.65), width: 2),
          boxShadow: [
            BoxShadow(color: p.accent.withValues(alpha: 0.35), blurRadius: 24),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.26),
          child: Image.asset(
            'assets/images/app_logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(
              child: Text('🐥', style: TextStyle(fontSize: size * 0.62)),
            ),
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final Color? iconColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tint = iconColor ?? p.accent;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      borderColor: tint.withValues(alpha: 0.26),
      blur: false,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  tint.withValues(alpha: 0.26),
                  tint.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tint.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: tint, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 11),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: tint, fontSize: 10.5, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const SectionTitle(this.title, {super.key, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [p.accent, p.secondaryAccent],
              ),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(foregroundColor: p.accent),
              child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const QuickAction(this.label, this.icon, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ActionChip(
      avatar: Icon(icon, color: p.accent, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      onPressed: () {
        triggerHaptic();
        onTap();
      },
      backgroundColor: p.panel.withValues(alpha: 0.85),
      side: BorderSide(color: p.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
    );
  }
}

class EmptyHint extends StatelessWidget {
  final String text;
  final String emoji;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyHint(
    this.text, {
    super.key,
    this.emoji = '🐥',
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14, height: 1.5),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AvatarArt extends StatelessWidget {
  final String id;
  final double size;

  const AvatarArt({super.key, required this.id, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final i = (int.tryParse(id.split('_').last) ?? 0).clamp(0, 24).toInt();
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        'assets/avatars/avatar_$i.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: context.panelAlt,
          alignment: Alignment.center,
          child: Text(
            avatarFallbackEmojis[i % avatarFallbackEmojis.length],
            style: TextStyle(fontSize: size * 0.58),
          ),
        ),
      ),
    );
  }
}

class AvatarWithWear extends StatelessWidget {
  final String avatarId;
  final String wearId;
  final double size;

  const AvatarWithWear({
    super.key,
    required this.avatarId,
    required this.wearId,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final i = (int.tryParse(wearId.split('_').last) ?? 0).clamp(0, wearEmojis.length - 1).toInt();
    final badgeSize = (size * 0.38).clamp(20.0, 36.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.32),
            gradient: LinearGradient(colors: [p.accent, p.secondaryAccent]),
            boxShadow: [
              BoxShadow(color: p.accent.withValues(alpha: 0.32), blurRadius: 14),
            ],
          ),
          child: AvatarArt(id: avatarId, size: size),
        ),
        Positioned(
          left: -6,
          bottom: -6,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.panel,
              shape: BoxShape.circle,
              border: Border.all(color: p.accent, width: 1.6),
            ),
            child: Text(wearEmojis[i], style: TextStyle(fontSize: badgeSize * 0.54)),
          ),
        ),
      ],
    );
  }
}

class BadgePill extends StatelessWidget {
  final String label;
  final Color color;

  const BadgePill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w800),
      ),
    );
  }
}

Color priorityColor(String priority, ThemePalette p) {
  switch (priority) {
    case 'عاجلة':
      return p.danger;
    case 'عالية':
      return p.warning;
    case 'منخفضة':
      return p.muted;
    default:
      return p.accent;
  }
}

Color difficultyColor(String difficulty, ThemePalette p) {
  switch (difficulty) {
    case 'صعبة':
      return p.danger;
    case 'سهلة':
      return p.success;
    default:
      return p.secondaryAccent;
  }
}

class CircularProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget child;

  const CircularProgressRing({
    super.key,
    required this.progress,
    required this.size,
    required this.child,
    this.strokeWidth = 10,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
          trackColor: Colors.white.withValues(alpha: 0.08),
          activeColor: color ?? p.accent,
          secondaryColor: p.secondaryAccent,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color activeColor;
  final Color secondaryColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.activeColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final glowPaint = Paint()
        ..color = activeColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, glowPaint);

      final activePaint = Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 1.5 * math.pi,
          colors: [activeColor, secondaryColor, activeColor],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, activePaint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.activeColor != activeColor;
}

class WeeklyBarChart extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final String unit;
  final Color? barColor;

  const WeeklyBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.unit = '',
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeColor = barColor ?? p.accent;
    final maxVal = values.fold<int>(1, (a, b) => b > a ? b : a);
    return SizedBox(
      height: 152,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final v = values[i];
          final ratio = maxVal == 0 ? 0.0 : (v / maxVal).clamp(0.0, 1.0);
          final isToday = i == values.length - 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    v == 0 ? '0' : '$v$unit',
                    style: TextStyle(
                      fontSize: 10,
                      color: isToday ? activeColor : p.muted,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 92 * (ratio == 0 ? 0.06 : ratio),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isToday
                            ? [activeColor, p.secondaryAccent]
                            : [
                                activeColor.withValues(alpha: 0.55),
                                activeColor.withValues(alpha: 0.18),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isToday
                          ? [
                              BoxShadow(
                                color: activeColor.withValues(alpha: 0.35),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isToday ? p.textPrimary : p.muted,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

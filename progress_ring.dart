import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';

/// حلقة تقدّم متحركة تعرض نسبة الإنجاز.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.done,
    required this.total,
    this.size = 90,
    this.onDark = true,
  });

  final int done;
  final int total;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : done / total;
    final textColor =
        onDark ? Colors.white : Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: v,
                strokeWidth: size * 0.09,
                strokeCap: StrokeCap.round,
                color: AppColors.gold,
                backgroundColor: (onDark ? Colors.white : AppColors.navy)
                    .withValues(alpha: 0.12),
              ),
            ),
            Text(
              Formatters.percent(done, total),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

class TempoCard extends StatelessWidget {
  const TempoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.gradient,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final Color? backgroundColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = context.tempoTheme;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(borderRadius);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: gradient == null
                ? (backgroundColor ?? theme.cardTheme.color)
                : null,
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(
              color: borderColor ?? ext.border,
              width: 1,
            ),
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

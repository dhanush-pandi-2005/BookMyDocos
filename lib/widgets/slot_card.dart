import 'package:material_ui/material_ui.dart';

import '../models/slot.dart';
import '../theme/app_theme.dart';

/// Displays an individual appointment slot as a selectable teal-outlined button
/// or a disabled grey button when already booked.
class SlotCard extends StatelessWidget {
  final Slot slot;
  final bool isBooked;
  final VoidCallback? onTap;

  const SlotCard({
    super.key,
    required this.slot,
    required this.isBooked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final Color bgColor = isBooked
        ? (isDark ? AppColors.disabledBgDark : AppColors.disabledBgLight)
        : colorScheme.surface;
    final Color borderColor = isBooked
        ? (isDark ? AppColors.borderDark : const Color(0xFFCBD5E1))
        : colorScheme.primary;
    final Color textColor = isBooked
        ? (isDark ? AppColors.disabledTextDark : AppColors.disabledTextLight)
        : colorScheme.primary;

    return Semantics(
      button: true,
      enabled: !isBooked,
      label: isBooked
          ? '${slot.formattedTime}, booked and unavailable'
          : '${slot.formattedTime}, available, tap to book',
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          // Strictly disable taps on already booked slots.
          onTap: isBooked ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Container(
            constraints: const BoxConstraints(minWidth: 118, minHeight: 54),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: borderColor,
                width: isBooked ? 1 : 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isBooked
                          ? Icons.block_rounded
                          : Icons.schedule_rounded,
                      size: 14,
                      color: textColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      slot.formattedTime,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        decoration:
                            isBooked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isBooked ? 'Booked' : 'Available',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isBooked
                        ? (isDark
                            ? AppColors.disabledTextDark
                            : AppColors.disabledTextLight)
                        : (isDark
                            ? const Color(0xFF4ADE80)
                            : AppColors.success),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

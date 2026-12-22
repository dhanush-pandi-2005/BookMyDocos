import 'package:material_ui/material_ui.dart';

import '../models/slot.dart';
import '../theme/app_theme.dart';

/// Displays an individual appointment slot matching the reference 2-column grid tile.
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
        ? (isDark ? AppColors.borderDark : const Color(0xFFDDE3EA))
        : colorScheme.primary;
    final Color timeColor = isBooked
        ? (isDark ? AppColors.disabledTextDark : AppColors.disabledTextLight)
        : colorScheme.primary;
    final Color statusColor = isBooked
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
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: borderColor,
                width: isBooked ? 1 : 1.35,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  slot.formattedTime,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14.5,
                    color: timeColor,
                    fontWeight: FontWeight.w600,
                    decoration: isBooked ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isBooked ? 'Booked' : 'Available',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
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

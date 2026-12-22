import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Horizontally scrollable specialty filter chips.
class SpecialtyFilter extends StatelessWidget {
  final List<String> specialties;
  final String selectedSpecialty;
  final ValueChanged<String> onSelected;

  const SpecialtyFilter({
    super.key,
    required this.specialties,
    required this.selectedSpecialty,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: specialties.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final String specialty = specialties[index];
          final bool isSelected = specialty == selectedSpecialty;

          return Semantics(
            button: true,
            selected: isSelected,
            label: '$specialty specialty filter',
            child: InkWell(
              onTap: () => onSelected(specialty),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : colorScheme.outlineVariant,
                    width: isSelected ? 1.2 : 1,
                  ),
                  boxShadow: isSelected
                      ? <BoxShadow>[
                          BoxShadow(
                            color: isDark
                                ? AppColors.shadowDark
                                : const Color(0x2400897B),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      specialtyIcon(specialty),
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      specialty,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        color: isSelected
                            ? Colors.white
                            : colorScheme.onSurface,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Maps medical specialties to consistent Material icons across the app.
IconData specialtyIcon(String specialty) {
  switch (specialty.toLowerCase()) {
    case 'cardiology':
      return Icons.favorite_rounded;
    case 'dermatology':
      return Icons.spa_rounded;
    case 'pediatrics':
      return Icons.child_care_rounded;
    case 'orthopedics':
      return Icons.accessibility_new_rounded;
    case 'general medicine':
      return Icons.medical_services_rounded;
    case 'all':
    default:
      return Icons.grid_view_rounded;
  }
}

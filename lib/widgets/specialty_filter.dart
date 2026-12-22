import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Horizontally scrollable specialty pill filter chips matching the reference UI.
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

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: specialties.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppSpacing.sm),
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
                  vertical: 8,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : colorScheme.outlineVariant,
                    width: 1,
                  ),
                ),
                child: Text(
                  specialty,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                    color: isSelected ? Colors.white : colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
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

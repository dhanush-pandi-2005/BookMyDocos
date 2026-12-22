import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/slot.dart';
import '../providers/doctor_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/doctor_card.dart';
import '../widgets/empty_widget.dart';
import '../widgets/slot_card.dart';
import 'booking_success_screen.dart';

/// Displays a doctor's profile details and appointment slots grouped by date.
class DoctorDetailScreen extends StatelessWidget {
  final Doctor doctor;

  const DoctorDetailScreen({
    super.key,
    required this.doctor,
  });

  Future<void> _onSlotSelected(
    BuildContext context,
    Doctor liveDoctor,
    Slot slot,
  ) async {
    final DoctorProvider provider = context.read<DoctorProvider>();

    // Defensive check so booked slots can never open the booking sheet.
    if (provider.isSlotBooked(liveDoctor.id, slot)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This slot is already booked. Please choose another time.'),
        ),
      );
      return;
    }

    provider.clearBookingError();
    final Appointment? appointment = await showBookingSheet(
      context: context,
      doctor: liveDoctor,
      slot: slot,
    );

    if (appointment == null || !context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingSuccessScreen(appointment: appointment),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DoctorProvider provider = context.watch<DoctorProvider>();
    // Always read the live doctor from Provider so newly booked slots update immediately.
    final Doctor liveDoctor = provider.getDoctorById(doctor.id) ?? doctor;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Map<String, List<Slot>> groupedSlots = liveDoctor.slotsByDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Details'),
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool isTablet =
              constraints.maxWidth >= AppSpacing.tabletBreakpoint;
          final double horizontalPadding =
              isTablet ? AppSpacing.xxl : AppSpacing.lg;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.sm,
                  horizontalPadding,
                  AppSpacing.xxxl,
                ),
                children: <Widget>[
                  _DoctorProfileCard(doctor: liveDoctor),
                  const SizedBox(height: AppSpacing.xxl),

                  // Section title + Legend
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Appointment Slots',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      if (!liveDoctor.hasNoSlots)
                        Text(
                          '${liveDoctor.availableSlotCount} open',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: liveDoctor.allSlotsBooked
                                ? (isDark
                                    ? const Color(0xFFF87171)
                                    : AppColors.error)
                                : colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  if (!liveDoctor.hasNoSlots) ...<Widget>[
                    const _SlotLegend(),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // All slots booked notice banner
                  if (liveDoctor.allSlotsBooked) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.warningBgDark
                            : AppColors.warningBgLight,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF92400E)
                              : const Color(0xFFFCD34D),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.event_busy_rounded,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'All slots are currently booked',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isDark
                                        ? const Color(0xFFFDE68A)
                                        : const Color(0xFF92400E),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Please check back later or browse another ${liveDoctor.specialty} specialist.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? const Color(0xFFFCD34D)
                                        : const Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Empty state when no slots exist at all
                  if (liveDoctor.hasNoSlots)
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: EmptyWidget(
                        icon: Icons.event_available_outlined,
                        title: 'No slots available yet',
                        message:
                            '${liveDoctor.name} has not opened any appointment slots at the moment. Please check back later.',
                        actionLabel: 'Browse Other Doctors',
                        onAction: () => Navigator.of(context).pop(),
                      ),
                    )
                  else
                    ...groupedSlots.entries.map((MapEntry<String, List<Slot>> entry) {
                      final String date = entry.key;
                      final List<Slot> dateSlots = entry.value;
                      final int openCount = dateSlots
                          .where(
                            (Slot slot) =>
                                !provider.isSlotBooked(liveDoctor.id, slot),
                          )
                          .length;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border:
                                Border.all(color: colorScheme.outlineVariant),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: isDark
                                    ? AppColors.shadowDark
                                    : AppColors.shadowLight,
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer,
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                    ),
                                    child: Icon(
                                      Icons.calendar_today_rounded,
                                      size: 16,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Text(
                                      formatDisplayDate(date),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: openCount > 0
                                          ? (isDark
                                              ? AppColors.successBgDark
                                              : AppColors.successBgLight)
                                          : (isDark
                                              ? AppColors.disabledBgDark
                                              : AppColors.disabledBgLight),
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.pill),
                                    ),
                                    child: Text(
                                      openCount > 0
                                          ? '$openCount available'
                                          : 'Full',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: openCount > 0
                                            ? (isDark
                                                ? const Color(0xFF86EFAC)
                                                : const Color(0xFF15803D))
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                children: dateSlots.map((Slot slot) {
                                  final bool booked = provider.isSlotBooked(
                                    liveDoctor.id,
                                    slot,
                                  );
                                  return SlotCard(
                                    slot: slot,
                                    isBooked: booked,
                                    onTap: booked
                                        ? null
                                        : () => _onSlotSelected(
                                              context,
                                              liveDoctor,
                                              slot,
                                            ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DoctorProfileCard extends StatelessWidget {
  final Doctor doctor;

  const _DoctorProfileCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: isDark ? AppColors.shadowDark : AppColors.shadowLight,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              DoctorAvatar(
                initials: doctor.initials,
                specialty: doctor.specialty,
                size: 76,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      doctor.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        doctor.specialty,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: _ProfileMetric(
                  icon: Icons.workspace_premium_rounded,
                  label: 'Experience',
                  value: '${doctor.experienceYears} years',
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: colorScheme.outlineVariant,
              ),
              Expanded(
                child: _ProfileMetric(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Consultation Fee',
                  value: doctor.formattedFee,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SlotLegend extends StatelessWidget {
  const _SlotLegend();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        _LegendItem(
          borderColor: colorScheme.primary,
          fillColor: colorScheme.surface,
          label: 'Available',
        ),
        _LegendItem(
          borderColor: isDark ? AppColors.borderDark : const Color(0xFFCBD5E1),
          fillColor:
              isDark ? AppColors.disabledBgDark : AppColors.disabledBgLight,
          label: 'Booked',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color borderColor;
  final Color fillColor;
  final String label;

  const _LegendItem({
    required this.borderColor,
    required this.fillColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

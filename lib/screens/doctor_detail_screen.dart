import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/slot.dart';
import '../providers/doctor_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/empty_widget.dart';
import '../widgets/slot_card.dart';
import '../widgets/stethoscope_icon.dart';
import 'booking_success_screen.dart';

/// Displays a doctor's profile, soft-mint consultation fee card, and 2-column
/// appointment slots grouped by date matching the BookMyDOC reference UI.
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
          content: Text(
            'This slot is already booked. Please choose another time.',
          ),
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
              isTablet ? AppSpacing.xxl : AppSpacing.xl;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.xl,
                  horizontalPadding,
                  AppSpacing.xxxl,
                ),
                children: <Widget>[
                  // Profile header
                  Row(
                    children: <Widget>[
                      const StethoscopeAvatar(size: 74),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              liveDoctor.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              liveDoctor.specialty,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${liveDoctor.experienceYears} years experience',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Soft-mint consultation fee card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.secondaryDark : AppColors.softMint,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Consultation fee',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFF99F6E4)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          liveDoctor.formattedFee,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Slots heading
                  Text(
                    'Available appointment slots',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // All slots booked notice banner
                  if (liveDoctor.allSlotsBooked) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md + 2),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.warningBgDark
                            : AppColors.warningBgLight,
                        borderRadius: BorderRadius.circular(AppRadii.md),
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
                            size: 20,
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
                                  'Please check back later or choose another ${liveDoctor.specialty} specialist.',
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
                        title: 'No Slots Available',
                        message:
                            '${liveDoctor.name} has not opened any appointment slots yet. Please check back later.',
                        actionLabel: 'Browse Doctors',
                        onAction: () => Navigator.of(context).pop(),
                      ),
                    )
                  else ...<Widget>[
                    ...groupedSlots.entries.map(
                      (MapEntry<String, List<Slot>> entry) {
                        final String date = entry.key;
                        final List<Slot> dateSlots = entry.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 17,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    formatLongDisplayDate(date),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _TwoColumnSlotGrid(
                                slots: dateSlots,
                                isBookedResolver: (Slot slot) =>
                                    provider.isSlotBooked(liveDoctor.id, slot),
                                onSlotTap: (Slot slot) => _onSlotSelected(
                                  context,
                                  liveDoctor,
                                  slot,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const _SlotLegend(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TwoColumnSlotGrid extends StatelessWidget {
  final List<Slot> slots;
  final bool Function(Slot slot) isBookedResolver;
  final ValueChanged<Slot> onSlotTap;

  const _TwoColumnSlotGrid({
    required this.slots,
    required this.isBookedResolver,
    required this.onSlotTap,
  });

  @override
  Widget build(BuildContext context) {
    final int rowCount = (slots.length / 2).ceil();
    return Column(
      children: List<Widget>.generate(rowCount, (int rowIndex) {
        final int firstIndex = rowIndex * 2;
        final int secondIndex = firstIndex + 1;
        final Slot first = slots[firstIndex];
        final bool firstBooked = isBookedResolver(first);
        final Slot? second =
            secondIndex < slots.length ? slots[secondIndex] : null;
        final bool secondBooked = second != null && isBookedResolver(second);

        return Padding(
          padding: EdgeInsets.only(
            bottom: rowIndex == rowCount - 1 ? 0 : AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: SlotCard(
                  slot: first,
                  isBooked: firstBooked,
                  onTap: firstBooked ? null : () => onSlotTap(first),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: second != null
                    ? SlotCard(
                        slot: second,
                        isBooked: secondBooked,
                        onTap: secondBooked ? null : () => onSlotTap(second),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }),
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

    return Row(
      children: <Widget>[
        _LegendDot(color: colorScheme.primary, label: 'Available'),
        const SizedBox(width: AppSpacing.xxl + AppSpacing.md),
        _LegendDot(
          color: isDark ? AppColors.disabledTextDark : const Color(0xFFB0BEC5),
          label: 'Booked',
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 13.5,
              ),
        ),
      ],
    );
  }
}

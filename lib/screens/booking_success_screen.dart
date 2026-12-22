import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../theme/app_theme.dart';
import 'my_appointments_screen.dart';

/// Visually appealing confirmation screen shown after booking an appointment.
class BookingSuccessScreen extends StatefulWidget {
  final Appointment appointment;

  const BookingSuccessScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.9, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _viewMyAppointments() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MyAppointmentsScreen(),
      ),
    );
  }

  void _backToHome() {
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  void _backToDoctorDetails() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Appointment appointment = widget.appointment;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _backToDoctorDetails,
          tooltip: 'Back to Doctor Details',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Confirmation'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Animated success checkmark
                  Center(
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.successBgDark
                              : AppColors.successBgLight,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Appointment Confirmed!',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Your visit has been successfully scheduled. We have reserved your time slot.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Appointment details summary card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: isDark
                                    ? AppColors.shadowDark
                                    : AppColors.shadowLight,
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: <Widget>[
                              _DetailRow(
                                icon: Icons.medical_services_rounded,
                                label: 'Doctor',
                                value: appointment.doctorName,
                              ),
                              const _SpacedDivider(),
                              _DetailRow(
                                icon: Icons.calendar_today_rounded,
                                label: 'Date',
                                value: appointment.formattedDate,
                              ),
                              const _SpacedDivider(),
                              _DetailRow(
                                icon: Icons.schedule_rounded,
                                label: 'Time',
                                value: appointment.formattedTime,
                              ),
                              const _SpacedDivider(),
                              _DetailRow(
                                icon: Icons.person_rounded,
                                label: 'Patient',
                                value: appointment.patientName,
                              ),
                              const _SpacedDivider(),
                              _DetailRow(
                                icon: Icons.currency_rupee_rounded,
                                label: 'Consultation Fee',
                                value: appointment.formattedFee,
                                valueColor: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        ElevatedButton.icon(
                          onPressed: _viewMyAppointments,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          icon: const Icon(Icons.calendar_month_rounded, size: 19),
                          label: const Text('View My Appointments'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: _backToHome,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          icon: const Icon(Icons.home_rounded, size: 19),
                          label: const Text('Back to Home'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: _backToDoctorDetails,
                          child: const Text('Back to Doctor Details'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor ?? theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _SpacedDivider extends StatelessWidget {
  const _SpacedDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Divider(),
    );
  }
}

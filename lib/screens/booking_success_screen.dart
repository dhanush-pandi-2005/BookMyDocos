import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/slot.dart';
import '../theme/app_theme.dart';
import 'my_appointments_screen.dart';

/// Clean confirmation screen with animated green checkmark and confetti accents
/// matching the BookMyDOC reference design.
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
      duration: const Duration(milliseconds: 700),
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
    final Appointment appointment = widget.appointment;
    final String mediumDate = formatMediumDisplayDate(appointment.date);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _backToDoctorDetails,
          tooltip: 'Back to Doctor Details',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Booking Confirmed'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Animated green check circle with confetti accents
                  Center(
                    child: SizedBox(
                      width: 176,
                      height: 140,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (BuildContext context, Widget? child) {
                          return CustomPaint(
                            painter: _ConfettiPainter(
                              progress: _fadeAnimation.value,
                            ),
                            child: Center(
                              child: ScaleTransition(
                                scale: _scaleAnimation,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            color: AppColors.successBright,
                            shape: BoxShape.circle,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Color(0x332ECC71),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Appointment Confirmed!',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text.rich(
                          TextSpan(
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                            children: <InlineSpan>[
                              const TextSpan(text: 'Your appointment with\n'),
                              TextSpan(
                                text: appointment.doctorName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const TextSpan(text: ' on\n'),
                              TextSpan(
                                text:
                                    '$mediumDate at ${appointment.formattedTime}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const TextSpan(text: '\nhas been confirmed.'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Compact patient & fee pill keeping required summary details visible
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm + 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            'Patient: ${appointment.patientName}  •  Fee: ${appointment.formattedFee}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl + AppSpacing.sm),

                        // Pill action buttons matching reference UI
                        ElevatedButton(
                          onPressed: _viewMyAppointments,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                          child: const Text('View My Appointments'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton(
                          onPressed: _backToHome,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                          child: const Text('Back to Home'),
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

class _ConfettiPainter extends CustomPainter {
  final double progress;

  const _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final List<_ConfettiBit> bits = <_ConfettiBit>[
      const _ConfettiBit(angle: -2.4, dist: 62, len: 10, color: Color(0xFFF59E0B)),
      const _ConfettiBit(angle: -1.75, dist: 64, len: 8, color: Color(0xFF00796B)),
      const _ConfettiBit(angle: -1.0, dist: 60, len: 9, color: Color(0xFFEF4444)),
      const _ConfettiBit(angle: -0.45, dist: 68, len: 11, color: Color(0xFF3B82F6)),
      const _ConfettiBit(angle: 0.25, dist: 66, len: 9, color: Color(0xFF22C55E)),
      const _ConfettiBit(angle: 0.85, dist: 60, len: 8, color: Color(0xFFF59E0B)),
      const _ConfettiBit(angle: 2.35, dist: 64, len: 10, color: Color(0xFFEF4444)),
      const _ConfettiBit(angle: 2.95, dist: 66, len: 9, color: Color(0xFF00796B)),
    ];

    for (final _ConfettiBit bit in bits) {
      final double r = 40 + (bit.dist - 40) * progress;
      final Offset pos = Offset(
        center.dx + math.cos(bit.angle) * r,
        center.dy + math.sin(bit.angle) * r,
      );
      final Paint paint = Paint()
        ..color = bit.color.withAlpha((255 * progress).round())
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;

      final Offset end = Offset(
        pos.dx + math.cos(bit.angle + 0.5) * bit.len,
        pos.dy + math.sin(bit.angle + 0.5) * bit.len,
      );
      canvas.drawLine(pos, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _ConfettiBit {
  final double angle;
  final double dist;
  final double len;
  final Color color;

  const _ConfettiBit({
    required this.angle,
    required this.dist,
    required this.len,
    required this.color,
  });
}

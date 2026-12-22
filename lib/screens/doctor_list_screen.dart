import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/doctor.dart';
import '../providers/doctor_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/doctor_card.dart';
import '../widgets/empty_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/specialty_filter.dart';
import 'doctor_detail_screen.dart';
import 'my_appointments_screen.dart';

/// Home screen featuring a deep teal hero header seamlessly curving into a
/// clean white rounded sheet with pill search, specialty chips, and doctor cards.
class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDoctorDetails(Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DoctorDetailScreen(doctor: doctor),
      ),
    );
  }

  void _openMyAppointments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MyAppointmentsScreen(),
      ),
    );
  }

  void _clearAllFilters(DoctorProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final DoctorProvider provider = context.watch<DoctorProvider>();
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color headerBg = isDark ? const Color(0xFF005B52) : AppColors.primary;
    final int appointmentCount = provider.appointments.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: headerBg,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Deep teal hero header
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Text(
                              'BookMyDOC',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: _openMyAppointments,
                              tooltip: 'My Appointments',
                              icon: Badge(
                                isLabelVisible: appointmentCount > 0,
                                label: Text('$appointmentCount'),
                                backgroundColor: const Color(0xFF0F172A),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: provider.toggleTheme,
                              tooltip: provider.isDarkMode
                                  ? 'Switch to light theme'
                                  : 'Switch to dark theme',
                              icon: Icon(
                                provider.isDarkMode
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                color: Colors.white,
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'More options',
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                color: Colors.white,
                              ),
                              onSelected: (String value) {
                                if (value == 'refresh') {
                                  provider.loadDoctors();
                                } else if (value == 'simulate_error') {
                                  provider.simulateApiFailure();
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<String>>[
                                const PopupMenuItem<String>(
                                  value: 'refresh',
                                  child: Row(
                                    children: <Widget>[
                                      Icon(Icons.refresh_rounded, size: 18),
                                      SizedBox(width: AppSpacing.sm),
                                      Text('Refresh Doctors'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem<String>(
                                  value: 'simulate_error',
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.bug_report_outlined,
                                        size: 18,
                                        color: AppColors.error,
                                      ),
                                      SizedBox(width: AppSpacing.sm),
                                      Text('Simulate API Error'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const Text(
                          'Find your doctor',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            height: 1.15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Book your appointment with trusted specialists',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFFE0F2F1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // White rounded-top content sheet
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.backgroundDark
                        : AppColors.surfaceLight,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadii.sheetTop),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadii.sheetTop),
                    ),
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => provider.loadDoctors(),
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                          final bool isTablet = constraints.maxWidth >=
                              AppSpacing.tabletBreakpoint;
                          final double horizontalPadding =
                              isTablet ? AppSpacing.xxl : AppSpacing.lg;

                          return Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: AppSpacing.maxContentWidth,
                              ),
                              child: CustomScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                slivers: <Widget>[
                                  SliverPadding(
                                    padding: EdgeInsets.fromLTRB(
                                      horizontalPadding,
                                      AppSpacing.xl,
                                      horizontalPadding,
                                      AppSpacing.lg,
                                    ),
                                    sliver: SliverToBoxAdapter(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          // Pill search bar
                                          TextField(
                                            controller: _searchController,
                                            onChanged:
                                                provider.updateSearchQuery,
                                            textInputAction:
                                                TextInputAction.search,
                                            decoration: InputDecoration(
                                              hintText: 'Search doctor name...',
                                              filled: true,
                                              fillColor: colorScheme.surface,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: AppSpacing.lg,
                                                vertical: 13,
                                              ),
                                              prefixIcon: const Icon(
                                                Icons.search_rounded,
                                                size: 21,
                                              ),
                                              suffixIcon: provider
                                                      .searchQuery.isNotEmpty
                                                  ? IconButton(
                                                      onPressed: () {
                                                        _searchController
                                                            .clear();
                                                        provider
                                                            .updateSearchQuery(
                                                          '',
                                                        );
                                                      },
                                                      tooltip: 'Clear search',
                                                      icon: const Icon(
                                                        Icons.close_rounded,
                                                        size: 20,
                                                      ),
                                                    )
                                                  : null,
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.pill,
                                                ),
                                                borderSide: BorderSide(
                                                  color: colorScheme
                                                      .outlineVariant,
                                                ),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.pill,
                                                ),
                                                borderSide: BorderSide(
                                                  color: colorScheme
                                                      .outlineVariant,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.pill,
                                                ),
                                                borderSide: BorderSide(
                                                  color: colorScheme.primary,
                                                  width: 1.4,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.md),

                                          // Pill specialty filter chips
                                          SpecialtyFilter(
                                            specialties:
                                                DoctorProvider.specialties,
                                            selectedSpecialty:
                                                provider.selectedSpecialty,
                                            onSelected:
                                                provider.selectSpecialty,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Body state slivers
                                  ..._buildBodySlivers(
                                    provider: provider,
                                    isTablet: isTablet,
                                    horizontalPadding: horizontalPadding,
                                  ),

                                  const SliverToBoxAdapter(
                                    child: SizedBox(height: AppSpacing.xxxl),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBodySlivers({
    required DoctorProvider provider,
    required bool isTablet,
    required double horizontalPadding,
  }) {
    if (provider.isLoading) {
      return const <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingWidget(),
        ),
      ];
    }

    if (provider.errorMessage != null) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorWidget(
            title: 'Something Went Wrong',
            message: provider.errorMessage!,
            onRetry: () => provider.loadDoctors(),
          ),
        ),
      ];
    }

    final List<Doctor> doctors = provider.filteredDoctors;
    final bool hasActiveFilter = provider.searchQuery.trim().isNotEmpty ||
        provider.selectedSpecialty != 'All';

    if (doctors.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyWidget(
            icon: Icons.search_off_rounded,
            title: 'No Doctors Found',
            message: hasActiveFilter
                ? 'Try a different name or specialty'
                : 'No doctors are currently available.',
            actionLabel: hasActiveFilter ? 'Clear Filters' : 'Refresh',
            onAction: hasActiveFilter
                ? () => _clearAllFilters(provider)
                : () => provider.loadDoctors(),
          ),
        ),
      ];
    }

    if (isTablet) {
      return <Widget>[
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: SliverList.separated(
            itemCount: (doctors.length / 2).ceil(),
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int rowIndex) {
              final int firstIndex = rowIndex * 2;
              final int secondIndex = firstIndex + 1;
              final Doctor first = doctors[firstIndex];
              final Doctor? second =
                  secondIndex < doctors.length ? doctors[secondIndex] : null;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: DoctorCard(
                      doctor: first,
                      onTap: () => _openDoctorDetails(first),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: second != null
                        ? DoctorCard(
                            doctor: second,
                            onTap: () => _openDoctorDetails(second),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        ),
      ];
    }

    return <Widget>[
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        sliver: SliverList.separated(
          itemCount: doctors.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (BuildContext context, int index) {
            final Doctor doctor = doctors[index];
            return DoctorCard(
              doctor: doctor,
              onTap: () => _openDoctorDetails(doctor),
            );
          },
        ),
      ),
    ];
  }
}

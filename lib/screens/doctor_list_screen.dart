import 'package:material_ui/material_ui.dart';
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

/// Home screen displaying the BookMyDOC header, search bar, specialty filters,
/// and responsive list/grid of doctors.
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
    final int appointmentCount = provider.appointments.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const _BrandLogo(),
        actions: <Widget>[
          IconButton(
            onPressed: _openMyAppointments,
            tooltip: 'My Appointments',
            icon: Badge(
              isLabelVisible: appointmentCount > 0,
              label: Text('$appointmentCount'),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.calendar_month_rounded),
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
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (String value) {
              if (value == 'refresh') {
                provider.loadDoctors();
              } else if (value == 'simulate_error') {
                provider.simulateApiFailure();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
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
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => provider.loadDoctors(),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isTablet =
                constraints.maxWidth >= AppSpacing.tabletBreakpoint;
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
                        AppSpacing.md,
                        horizontalPadding,
                        AppSpacing.lg,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Find your doctor',
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Book your appointment with trusted specialists',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            // Real-time search bar
                            TextField(
                              controller: _searchController,
                              onChanged: provider.updateSearchQuery,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Search doctors by name...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: provider.searchQuery.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          provider.updateSearchQuery('');
                                        },
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.close_rounded),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Specialty filter chips
                            SpecialtyFilter(
                              specialties: DoctorProvider.specialties,
                              selectedSpecialty: provider.selectedSpecialty,
                              onSelected: provider.selectSpecialty,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Body state: Loading / Error / Empty / Doctor list
                    ..._buildBodySlivers(
                      provider: provider,
                      theme: theme,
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
    );
  }

  List<Widget> _buildBodySlivers({
    required DoctorProvider provider,
    required ThemeData theme,
    required bool isTablet,
    required double horizontalPadding,
  }) {
    if (provider.isLoading) {
      return <Widget>[
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: const SliverToBoxAdapter(
            child: LoadingWidget(cardCount: 4),
          ),
        ),
      ];
    }

    if (provider.errorMessage != null) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorWidget(
            title: 'Could not load doctors',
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
            icon: Icons.person_search_rounded,
            title: 'No matching doctors found',
            message: hasActiveFilter
                ? 'Try adjusting your search name or switching to another specialty.'
                : 'No doctors are currently listed. Pull down to refresh.',
            actionLabel: hasActiveFilter ? 'Clear Filters' : 'Refresh',
            onAction: hasActiveFilter
                ? () => _clearAllFilters(provider)
                : () => provider.loadDoctors(),
          ),
        ),
      ];
    }

    final String countLabel =
        doctors.length == 1 ? '1 doctor available' : '${doctors.length} doctors available';

    return <Widget>[
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          0,
          horizontalPadding,
          AppSpacing.md,
        ),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: <Widget>[
              Text(
                countLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (hasActiveFilter)
                TextButton(
                  onPressed: () => _clearAllFilters(provider),
                  child: const Text('Clear filters'),
                ),
            ],
          ),
        ),
      ),
      if (isTablet)
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: SliverList.separated(
            itemCount: (doctors.length / 2).ceil(),
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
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
                  const SizedBox(width: AppSpacing.lg),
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
        )
      else
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: SliverList.separated(
            itemCount: doctors.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.local_hospital_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: colorScheme.onSurface,
            ),
            children: const <TextSpan>[
              TextSpan(text: 'BookMy'),
              TextSpan(
                text: 'DOC',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'helper_home_screen.dart';
import 'helper_schedules_screen.dart';
import 'more_screen.dart';
import 'requester_home_screen.dart';
import 'settings_screens.dart';
import 'trips_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final cubit = context.read<AlkhairCubit>();

    if (state.loading) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 14),
              Text('بنجهز فيك الخير...'),
            ]),
          ),
        ),
      );
    }

    if (state.errorMessage.isNotEmpty) {
      return Scaffold(
        body: PageContainer(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.primary),
              const SizedBox(height: 12),
              Text('حصلت مشكلة في التحميل', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(state.errorMessage, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: cubit.bootstrap, icon: const Icon(Icons.refresh_rounded), label: const Text('حاول تاني')),
            ]),
          ),
        ),
      );
    }

    final isRequester = state.mode == UserMode.requester;

    final pages = <Widget>[
      isRequester ? const RequesterHomeScreen() : const HelperHomeScreen(),
      const TripsScreen(),
      isRequester ? const SavedPlacesScreen() : const HelperSchedulesScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: state.navIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.navIndex,
        onDestinationSelected: cubit.setNav,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(isRequester ? Icons.route_outlined : Icons.volunteer_activism_outlined),
            selectedIcon: Icon(isRequester ? Icons.route_rounded : Icons.volunteer_activism_rounded),
            label: isRequester ? 'طلباتي' : 'مساعداتي',
          ),
          NavigationDestination(
            icon: Icon(isRequester ? Icons.bookmark_border_rounded : Icons.calendar_month_outlined),
            selectedIcon: Icon(isRequester ? Icons.bookmark_rounded : Icons.calendar_month_rounded),
            label: isRequester ? 'أماكني' : 'جداولي',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'المزيد',
          ),
        ],
      ),
      floatingActionButton: isRequester && state.navIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.pushNamed(context, '/create-request'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('طلب مساعدة'),
            )
          : null,
    );
  }
}

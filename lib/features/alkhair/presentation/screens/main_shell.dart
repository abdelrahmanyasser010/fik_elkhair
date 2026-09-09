import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'helper_home_screen.dart';
import 'more_screen.dart';
import 'notifications_screen.dart';
import 'requester_home_screen.dart';
import 'trips_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final cubit = context.read<AlkhairCubit>();
    final pages = <Widget>[
      state.mode == UserMode.requester ? const RequesterHomeScreen() : const HelperHomeScreen(),
      const TripsScreen(),
      const NotificationsScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: state.navIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.navIndex,
        onDestinationSelected: cubit.setNav,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(state.mode == UserMode.requester ? Icons.route_outlined : Icons.volunteer_activism_outlined), selectedIcon: Icon(state.mode == UserMode.requester ? Icons.route_rounded : Icons.volunteer_activism_rounded), label: state.mode == UserMode.requester ? 'طلباتي' : 'مساعداتي'),
          NavigationDestination(icon: Badge(isLabelVisible: state.unreadCount > 0, label: Text('${state.unreadCount}'), child: const Icon(Icons.notifications_none_rounded)), selectedIcon: const Icon(Icons.notifications_rounded), label: 'الإشعارات'),
          const NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'المزيد'),
        ],
      ),
      floatingActionButton: state.mode == UserMode.requester && state.navIndex == 0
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

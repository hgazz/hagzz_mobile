import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_state.dart';
import 'package:bookit/features/home/view/home_screen.dart';
import 'package:bookit/features/profile/view/my_sessions_screen.dart';
import 'package:bookit/features/profile/view/profile_screen.dart';
import 'package:bookit/features/profile/view_model/my_sessions_cubit/my_sessions_cubit.dart';
import 'package:bookit/features/search/view/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  static const _screens = [
    HomeScreen(),
    SearchScreen(),
    MySessionsScreen(isBack: false),
    ProfileScreen(),
  ];

  /// A tab is built when it is first opened and then keeps its place.
  late final Set<int> _opened = {BottomNavBarCubit.get(context).currentIndex};

  @override
  Widget build(BuildContext context) {
    final icons = [
      (Symbols.home, 'nav.home'),
      (Symbols.search, 'nav.explore'),
      (Symbols.confirmation_number, 'nav.bookings'),
      (Symbols.person, 'nav.account'),
    ];
    return BlocConsumer<BottomNavBarCubit, BottomNavBarState>(
      listener: (context, state) {
        if (BottomNavBarCubit.get(context).currentIndex ==
            BottomNavBarCubit.bookings) {
          context.read<MySessionsCubit>().load();
        }
      },
      builder: (context, state) {
        final cubit = BottomNavBarCubit.get(context);
        _opened.add(cubit.currentIndex);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            body: IndexedStack(
              // Lists come from the server in one language, so changing the
              // language loads them again.
              key: ValueKey(Localizations.localeOf(context)),
              index: cubit.currentIndex,
              children: [
                for (var i = 0; i < _screens.length; i++)
                  _opened.contains(i) ? _screens[i] : const SizedBox.shrink(),
              ],
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.line))),
              child: NavigationBar(
                selectedIndex: cubit.currentIndex,
                onDestinationSelected: cubit.changeIndex,
                destinations: [
                  for (final (icon, label) in icons)
                    NavigationDestination(
                        icon: Icon(icon), label: context.t(label)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

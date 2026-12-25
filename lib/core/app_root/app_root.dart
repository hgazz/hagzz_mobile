import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/features/search/view_model/explore_cubit.dart';
import 'package:toastification/toastification.dart';
import 'dart:async';
import 'package:bookit/core/helper/analytics/analytics_service.dart';
import 'package:bookit/core/util/constants/app_functions/app_functions.dart';
import 'package:bookit/features/edit_profile/view_model/edit_profile_cubit.dart';
import 'package:bookit/features/following/view_model/following_cubit.dart';
import 'package:bookit/features/home/view_model/home_cubit.dart';
import 'package:bookit/features/profile/view_model/my_sessions_cubit/my_sessions_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../features/auth/view_model/auth_cubit/auth_cubit.dart';
import '../../features/auth/view_model/choose_sports_cubit/choose_sports_cubit.dart';
import '../../features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import '../../features/notifications/view_model/notification_cubit.dart';
import '../../features/profile/view_model/profile_cubit/profile_cubit.dart';
import '../../features/saved/view_model/saved_cubit.dart';
import '../../features/search/view_model/search_cubit.dart';
import '../../features/session/view_model/session_cubit.dart';
import '../../main.dart';
import '../design/formats.dart';
import '../helper/cach/cached_variables.dart';
import '../helper/dio/dio_helper.dart';
import '../helper/router/app_router.dart';
import '../helper/router/rout_constants.dart';
import '../util/constants/app_alert/app_alert.dart';
import '../util/constants/app_strings/app_strings.dart';
import '../util/widgets/address_widget/view_model/address_cubit.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  StreamSubscription<InternetStatus>? _connectionSubscription;

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    DioHelper.onSessionExpired = null;
    AnalyticsService.readiness.removeListener(_onAnalyticsReady);
    super.dispose();
  }

  void _onAnalyticsReady() {
    if (mounted) setState(() {});
  }

  /// Starts again as a visitor, instead of half signed in with an old session.
  void _onSessionExpired() {
    final current = navigatorKey.currentContext;
    if (!mounted || current == null || !current.mounted) return;
    BottomNavBarCubit.get(current).changeIndex(0);
    navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(RouteConstants.bottomNavBar, (_) => false);
    AppAlert.error(message: current.t('session.expired'), context: current);
  }

  @override
  void initState() {
    DioHelper.onSessionExpired = _onSessionExpired;
    AnalyticsService.readiness.addListener(_onAnalyticsReady);
    _connectionSubscription =
        InternetConnection().onStatusChange.listen((InternetStatus status) {
      AppFunctions.logPrint(message: "Statussss: $status");
      switch (status) {
        case InternetStatus.connected:
          toastification.dismissAll();
          break;
        case InternetStatus.disconnected:
          final currentContext = navigatorKey.currentContext;
          if (!mounted || currentContext == null || !currentContext.mounted) {
            return;
          }
          AppAlert.error(
              message: AppFunctions.translateText(
                  text: AppStrings.lostConnectionMessage,
                  context: currentContext),
              context: currentContext,
              hasDuration: false);
          break;
      }
    });
    super.initState();
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AuthCubit()),
          BlocProvider(create: (context) => ChooseSportsCubit()),
          BlocProvider(create: (context) => EditProfileCubit()),
          BlocProvider(create: (context) => HomeCubit()),
          BlocProvider(create: (context) => BottomNavBarCubit()),
          BlocProvider(create: (context) => SearchCubit()),
          BlocProvider(create: (context) => ExploreCubit()),
          BlocProvider(create: (context) => SessionCubit()),
          BlocProvider(create: (context) => SavedCubit()),
          BlocProvider(create: (context) => FollowingCubit()),
          BlocProvider(create: (context) => ProfileCubit()),
          BlocProvider(create: (context) => MySessionsCubit()),
          BlocProvider(create: (context) => NotificationCubit()),
          BlocProvider(create: (context) => AddressCubit()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, widget) => MaterialApp(
            title: "Hagzz",
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            onGenerateRoute: AppRouter.generateRoute,
            initialRoute: RouteConstants.init,
            navigatorObservers: [
              if (AnalyticsService.observer case final observer?) observer,
            ],
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            localeListResolutionCallback: (allLocales, supportedLocales) {
              final locale = allLocales?.first.languageCode;
              AppFunctions.logPrint(message: "Lan");
              if (locale == 'en') {
                CachedVariables.lang = locale;
                return const Locale('en');
              } else {
                CachedVariables.lang = locale;
                return const Locale('ar');
              }
            },
            theme: buildAppTheme(),
          ),
        ));
  }
}

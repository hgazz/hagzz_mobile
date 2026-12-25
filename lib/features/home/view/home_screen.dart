import 'package:bookit/features/auth/model/api_models/sports_model.dart';
import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_keys.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import 'package:bookit/features/edit_profile/view_model/edit_profile_cubit.dart';
import 'package:bookit/features/home/model/home_response_model/home_response_model.dart';
import 'package:bookit/features/home/view/widgets/academy_card.dart';
import 'package:bookit/features/home/view/widgets/mobile_catalog/mobile_catalog_screen.dart';
import 'package:bookit/features/home/view/widgets/mode_tiles.dart';
import 'package:bookit/features/home/view/widgets/slider_widget/slider_widget.dart';
import 'package:bookit/features/home/view_model/home_cubit.dart';
import 'package:bookit/features/notifications/view_model/notification_cubit.dart';
import 'package:bookit/features/search/view_model/explore_cubit.dart';
import 'package:bookit/features/venues/view/widgets/court_card.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
      create: (_) => CourtsCubit()..load(), child: const _HomeView());
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  @override
  void initState() {
    super.initState();
    if (CachedVariables.token != null) {
      EditProfileCubit.get(context).getUserData();
    }
    HomeCubit.get(context).getHomeData(context: context);
  }

  Future<void> _refresh() => Future.wait([
        HomeCubit.get(context).getHomeData(context: context),
        context.read<CourtsCubit>().load(),
      ]);

  void _explore(ExploreMode mode, {int? sportId}) {
    context.read<ExploreCubit>().show(mode, sportId: sportId);
    BottomNavBarCubit.get(context).changeIndex(BottomNavBarCubit.explore);
  }

  void _openSport(SportData sport) {
    final visual = SportVisual.of(id: sport.id, name: sport.name);
    final courts = context.read<CourtsCubit>().state;
    _explore(
        visual.hasCourts && courts.status == LoadStatus.ready
            ? ExploreMode.courts
            : ExploreMode.trainings,
        sportId: sport.id);
  }

  /// The account remembers its language; follow it on a new phone.
  Future<void> _followAccountLanguage() async {
    final language =
        EditProfileCubit.get(context).userModel?.data?.profile?.language;
    if (language == null || language == CachedVariables.lang) return;
    CachedVariables.lang = language;
    context.setLocale(Locale(language, ''));
    await CacheHelper.setData(key: CachedKeys.lang, value: language);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (_, state) =>
                  state is HomeLoadingState ||
                  state is HomeSuccessState ||
                  state is HomeErrorState,
              builder: (context, state) {
                final cubit = HomeCubit.get(context);
                final data =
                    state is HomeSuccessState ? cubit.homeData.data : null;
                return ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    _greeting(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ModeTiles(
                          onCourts: () => _explore(ExploreMode.courts),
                          onTrainings: () => _explore(ExploreMode.trainings)),
                    ),
                    const SizedBox(height: 20),
                    _courts(),
                    if (state is HomeErrorState)
                      StatusView.error(context, _refresh)
                    else if (data == null)
                      const Padding(
                          padding: EdgeInsets.all(16),
                          child: LoadingBlock(height: 200))
                    else
                      ..._sections(data),
                    const MobileCatalogEntry(),
                  ],
                );
              },
            ),
          ),
        ),
      );

  Widget _greeting() => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 16),
        child: Row(
          children: [
            Expanded(
              child: BlocConsumer<EditProfileCubit, EditProfileState>(
                listenWhen: (_, state) =>
                    state is GetUserProfileDataSuccessState,
                listener: (_, __) => _followAccountLanguage(),
                builder: (context, _) {
                  final name = CachedVariables.token == null
                      ? ''
                      : (EditProfileCubit.get(context)
                                  .userModel
                                  ?.data
                                  ?.profile
                                  ?.name ??
                              '')
                          .trim()
                          .split(' ')
                          .first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          name.isEmpty
                              ? context.t('home.greetingGuest')
                              : context.t('home.greeting', {'name': name}),
                          style: appFont(fontSize: 14, color: Palette.inkSoft)),
                      Text(context.t('home.question'),
                          style: appFont(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: Palette.ink)),
                    ],
                  );
                },
              ),
            ),
            const _Bell(),
          ],
        ),
      );

  Widget _courts() => BlocBuilder<CourtsCubit, CourtsState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading) {
            return const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: LoadingBlock(height: 220));
          }
          final free = state.courts
              .where((court) => court.nextSlots.isNotEmpty)
              .take(8)
              .toList();
          if (state.status != LoadStatus.ready || free.isEmpty) {
            return const SizedBox.shrink();
          }
          return _rail(
            context.t('home.courtsToday'),
            () => _explore(ExploreMode.courts),
            [
              for (final court in free)
                SizedBox(width: _cardWidth(context), child: CourtCard(court))
            ],
          );
        },
      );

  double _cardWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * .84).clamp(0.0, 360.0);

  List<Widget> _sections(Data data) {
    final sports = [
      for (final sport in data.sportsRelatedUserAuthenticated ?? <SportData>[])
        if (sport.name != null) sport
    ];
    final trainings = data.training ?? const [];
    final academies = data.academies ?? const [];
    final banners = data.banners ?? const [];
    return [
      if (sports.isNotEmpty)
        _rail(context.t('home.sports'), null, [
          for (final sport in sports)
            _SportButton(sport, onTap: () => _openSport(sport))
        ]),
      if (banners.isNotEmpty) ...[
        SliderWidget(banners),
        const SizedBox(height: 20),
      ],
      if (trainings.isNotEmpty)
        _rail(
          context.t('home.trainings'),
          () => _explore(ExploreMode.trainings),
          [
            for (var i = 0; i < trainings.length && i < 8; i++)
              TrainingCardWidget(
                  isVertical: false,
                  isPast: false,
                  trainingItem: trainings[i],
                  index: i)
          ],
        )
      else ...[
        SectionHeader(context.t('home.trainings')),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Text(context.t('home.noTrainings'),
              style: appFont(fontSize: 14, color: Palette.inkSoft)),
        ),
      ],
      if (academies.isNotEmpty)
        _rail(
          context.t('home.academies'),
          () => Navigator.pushNamed(context, RouteConstants.allAcademies),
          [for (final academy in academies) AcademyCard(academy)],
        ),
    ];
  }

  Widget _rail(String title, VoidCallback? onSeeAll, List<Widget> items) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title, onSeeAll: onSeeAll),
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    items[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _SportButton extends StatelessWidget {
  const _SportButton(this.sport, {required this.onTap});

  final SportData sport;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.control),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              SportBadge(SportVisual.of(id: sport.id, name: sport.name),
                  size: 58),
              const SizedBox(height: 6),
              Text(sport.name ?? '',
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style:
                      appFont(fontSize: 12, height: 1.3, color: Palette.ink)),
            ],
          ),
        ),
      );
}

class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    Widget button({required bool unread}) => IconButton(
          tooltip: context.t('home.notifications'),
          onPressed: () => Navigator.pushNamed(
              context,
              CachedVariables.token == null
                  ? RouteConstants.enterPhone
                  : RouteConstants.notification),
          icon: Badge(
              isLabelVisible: unread,
              backgroundColor: Palette.danger,
              child: const Icon(Symbols.notifications, size: 26)),
        );
    if (CachedVariables.token == null) return button(unread: false);
    return BlocProvider(
      create: (_) => NotificationCubit()..getNotifications(),
      child: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, _) => button(
            unread: NotificationCubit.get(context)
                    .notificationsModel
                    ?.data
                    ?.newNotifications
                    ?.isNotEmpty ??
                false),
      ),
    );
  }
}

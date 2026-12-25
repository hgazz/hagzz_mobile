import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/court_art.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/constants/app_functions/app_functions.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/core/util/models/local_models/details_data_model/details_data_model.dart';
import 'package:bookit/core/util/widgets/save_icon_widget/view/save_icon_widget.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import 'package:bookit/features/home/view/widgets/academy_card.dart';
import 'package:bookit/features/profile/view/widgets/bottom_sheet_widget.dart';
import 'package:bookit/features/search/view_model/explore_cubit.dart';
import 'package:bookit/features/session/model/local_model/checkout_model.dart';
import 'package:bookit/features/session/model/local_model/session_model.dart';
import 'package:bookit/features/session/model/training_details_response_model.dart';
import 'package:bookit/features/session/view/widgets/leave_bottom_sheet_widget/leave_bottom_sheet_widget.dart';
import 'package:bookit/features/session/view_model/session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Details of one training.
class SessionScreen extends StatefulWidget {
  final SessionLocalModel localModel;

  const SessionScreen({super.key, required this.localModel});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  SessionLocalModel get _args => widget.localModel;

  @override
  void initState() {
    super.initState();
    if (_args.longitude != null && _args.latitude != null) {
      AppFunctions.launchCoordinates(
          _args.latitude.toString(), _args.longitude.toString());
    }
  }

  void _back() => _args.isPushNotification
      ? AppFunctions.namedNavigateAndFinishTo(
          context: context, navigatedScreen: RouteConstants.bottomNavBar)
      : Navigator.pop(context);

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) =>
            SessionCubit()..getTrainingDetailsById(id: _args.sessionId),
        child: BlocBuilder<SessionCubit, SessionState>(
          builder: (context, state) {
            final cubit = SessionCubit.get(context);
            final data = cubit.trainingDetailsResponseModel?.data;
            final training = data?.training;
            if (training == null) {
              return Scaffold(
                appBar: AppBar(leading: BackButton(onPressed: _back)),
                body: state is GetTrainingDetailsByIdErrorState
                    ? StatusView.error(context,
                        () => cubit.getTrainingDetailsById(id: _args.sessionId))
                    : const LoadingList(),
              );
            }
            final visual = SportVisual.of(
                id: training.sport?.id ?? training.sportId,
                name: training.sport?.name);
            return Scaffold(
              body: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 188,
                    leading: BackButton(onPressed: _back),
                    backgroundColor: visual.surface,
                    foregroundColor: Colors.white,
                    systemOverlayStyle: SystemUiOverlayStyle.light,
                    actions: [
                      IconButton(
                          tooltip: context.t('training.share'),
                          onPressed: () =>
                              AppFunctions.shareApp(context: context),
                          icon: const Icon(Symbols.ios_share)),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                        collapseMode: CollapseMode.pin,
                        background: CourtArt(visual)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    sliver: SliverList.list(
                        children: _content(context, training, visual)),
                  ),
                ],
              ),
              bottomNavigationBar: _Actions(data: data!, id: _args.sessionId),
            );
          },
        ),
      );

  List<Widget> _content(
      BuildContext context, Training training, SportVisual visual) {
    final formats = Formats(context);
    final hours = [
      formats.clock(training.startTime),
      formats.clock(training.endTime)
    ].whereType<String>().join(' – ');
    final traits = [
      if ((training.level ?? '').isNotEmpty)
        isForEveryone(training.level)
            ? context.t('training.levelAll')
            : training.level!,
      if ((training.ageGroup ?? '').isNotEmpty)
        isForEveryone(training.ageGroup)
            ? context.t('training.agesAll')
            : training.ageGroup!,
      if ((training.gender ?? '').isNotEmpty && !isForEveryone(training.gender))
        training.gender!,
    ].join(context.isArabic ? '، ' : ', ');
    final address = (training.address?.address ?? '').trim();
    final classes = training.classes ?? const <Classes>[];
    const gap = SizedBox(height: 12);

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(training.name ?? '',
                style: appFont(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Palette.ink)),
          ),
          SaveIconWidget(
              key: ValueKey('save-${training.isFav}'),
              id: training.id ?? 0,
              isSaved: training.isFav ?? false,
              getSaveValue: (value) => training.isFav = value),
        ],
      ),
      const SizedBox(height: 4),
      Row(
        children: [
          Expanded(
              child: TrainingPrice(training.price, training.finalPrice,
                  currency: training.currency)),
          TrainingSeats(max: training.maxPlayers, joined: training.joinsCount),
        ],
      ),
      const SizedBox(height: 20),
      Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Heading(context.t('training.schedule')),
            if (training.classDays.isNotEmpty) ...[
              WeekStrip(training.classDays, size: 34),
              gap,
            ],
            if (hours.isNotEmpty) IconLine(Symbols.schedule, hours),
            if (traits.isNotEmpty) ...[
              const SizedBox(height: 6),
              IconLine(Symbols.signal_cellular_alt, traits, maxLines: 2),
            ],
            if ((training.classesCount ?? 0) > 0) ...[
              const SizedBox(height: 6),
              IconLine(
                  Symbols.event_repeat,
                  context.t('training.classes',
                      {'count': '${training.classesCount}'})),
            ],
          ],
        ),
      ),
      if ((training.description ?? '').trim().isNotEmpty) ...[
        gap,
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Heading(context.t('training.about')),
              Text(training.description!.trim(),
                  style: appFont(fontSize: 15, color: Palette.ink)),
            ],
          ),
        ),
      ],
      if (address.isNotEmpty) ...[
        gap,
        Surface(
          onTap: () => _openMap(training.address!),
          child: Row(
            children: [
              const Icon(Symbols.location_on, color: Palette.ink),
              const SizedBox(width: 12),
              Expanded(child: _Labelled(context.t('training.where'), address)),
              const Icon(Symbols.directions, color: Palette.ink),
            ],
          ),
        ),
      ],
      if (training.coach != null) ...[
        gap,
        _Person(
          label: context.t('training.coach'),
          name: training.coach!.name ?? '',
          image: PersonAvatar(training.coach!.image),
          onTap: () => Navigator.pushNamed(context, RouteConstants.coachProfile,
              arguments: DetailsDataModel(
                  id: training.coach!.id ?? 0,
                  name: training.coach!.name ?? '')),
        ),
      ],
      if (training.academy != null) ...[
        gap,
        _Person(
          label: context.t('training.academy'),
          name: training.academy!.commercialName ?? '',
          image:
              AcademyLogo(url: training.academy!.logo, sport: visual, size: 48),
          onTap: () => Navigator.pushNamed(
              context, RouteConstants.academyProfile,
              arguments: DetailsDataModel(
                  id: training.academy!.id ?? 0,
                  name: training.academy!.commercialName ?? '')),
        ),
      ],
      if (classes.isNotEmpty) ...[
        gap,
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Heading(context.t('training.classList')),
              for (var i = 0; i < classes.length; i++) ...[
                if (i > 0) const Divider(height: 20),
                _ClassItem(classes[i], open: classes[i].id == _args.classId),
              ],
            ],
          ),
        ),
      ],
    ];
  }

  void _openMap(AddressData address) {
    final latitude = double.tryParse(address.latitude ?? '');
    final longitude = double.tryParse(address.longitude ?? '');
    if (latitude != null && longitude != null) {
      AppFunctions.launchCoordinates('$latitude', '$longitude');
    } else {
      AppFunctions.launchMyUrl(
          url: Uri.https('www.google.com', '/maps/search/',
              {'api': '1', 'query': address.address}).toString());
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: appFont(
                fontSize: 17, fontWeight: FontWeight.w700, color: Palette.ink)),
      );
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: appFont(fontSize: 12, color: Palette.inkSoft)),
          Text(value,
              style: appFont(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Palette.ink)),
        ],
      );
}

class _Person extends StatelessWidget {
  const _Person(
      {required this.label,
      required this.name,
      required this.image,
      required this.onTap});

  final String label;
  final String name;
  final Widget image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Surface(
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            image,
            const SizedBox(width: 12),
            Expanded(child: _Labelled(label, name)),
            Icon(
                context.isArabic ? Symbols.chevron_left : Symbols.chevron_right,
                color: Palette.inkSoft),
          ],
        ),
      );
}

class _ClassItem extends StatelessWidget {
  const _ClassItem(this.item, {required this.open});

  final Classes item;

  /// Marked because a notification was about this class.
  final bool open;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    final date = DateTime.tryParse(item.date ?? '');
    final hours = [formats.clock(item.startTime), formats.clock(item.endTime)]
        .whereType<String>()
        .join(' – ');
    Widget lines(String title, List<String>? values) =>
        (values ?? const []).isEmpty
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                    '$title: ${values!.join(context.isArabic ? '، ' : ', ')}',
                    style: appFont(fontSize: 13, color: Palette.inkSoft)),
              );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
              color: open ? Palette.lemon : Palette.chalk,
              borderRadius: BorderRadius.circular(Corner.chip)),
          child: date == null
              ? const Icon(Symbols.event)
              : Column(
                  children: [
                    Text(formats.day(date),
                        style: appFont(
                            fontSize: 18,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink)),
                    Text(formats.month(date),
                        style: appFont(
                            fontSize: 11, height: 1.2, color: Palette.ink)),
                  ],
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title ?? '',
                  style: appFont(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Palette.ink)),
              Text([if (date != null) formats.weekday(date), hours].join('  '),
                  style: appFont(fontSize: 13, color: Palette.inkSoft)),
              lines(context.t('training.outcomes'), item.outComes),
              lines(context.t('training.bring'), item.bringWithMe),
            ],
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.data, required this.id});

  final Data data;
  final int id;

  @override
  Widget build(BuildContext context) {
    final training = data.training!;
    final max = training.maxPlayers ?? 0;
    final full = max > 0 && (training.joinsCount ?? 0) >= max;
    if (data.isJoined ?? false) {
      return ActionBarSurface(
        child: Row(
          children: [
            const Icon(Symbols.check_circle, fill: 1, color: Palette.leaf),
            const SizedBox(width: 8),
            Expanded(
                child: Text(context.t('training.joined'),
                    style: appFont(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Palette.ink))),
            TextButton(
                style: TextButton.styleFrom(foregroundColor: Palette.danger),
                onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (context) => BottomSheetWidget(
                        title: AppStrings.reason,
                        height: MediaQuery.sizeOf(context).height * .6,
                        child: LeaveBottomSheetWidget(trainingId: id))),
                child: Text(context.t('training.leave'))),
          ],
        ),
      );
    }
    final (label, action) = full
        ? (
            'training.similar',
            () {
              context.read<ExploreCubit>().show(ExploreMode.trainings,
                  sportId: training.sport?.id ?? training.sportId);
              BottomNavBarCubit.get(context)
                  .changeIndex(BottomNavBarCubit.explore);
              AppFunctions.namedNavigateAndFinishTo(
                  context: context,
                  navigatedScreen: RouteConstants.bottomNavBar);
            }
          )
        : CachedVariables.token == null
            ? (
                'training.signIn',
                () => Navigator.pushNamed(context, RouteConstants.enterPhone)
              )
            : (
                'training.join',
                () => Navigator.pushNamed(
                    context, RouteConstants.sessionCheckOut,
                    arguments: CheckoutModel(id: id, isNotification: false))
              );
    return ActionBarSurface(
        child: FilledButton(
            key: const Key('training-action'),
            onPressed: action,
            child: Text(context.t(label))));
  }
}

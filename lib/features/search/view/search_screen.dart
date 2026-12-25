import 'dart:async';

import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/auth/model/api_models/sports_model.dart';
import 'package:bookit/features/auth/view_model/choose_sports_cubit/choose_sports_cubit.dart';
import 'package:bookit/features/profile/view/widgets/bottom_sheet_widget.dart';
import 'package:bookit/features/search/view/widgets/filter_widget.dart';
import 'package:bookit/features/search/view_model/explore_cubit.dart';
import 'package:bookit/features/search/view_model/search_cubit.dart';
import 'package:bookit/features/venues/view/widgets/court_card.dart';
import 'package:bookit/features/venues/view/widgets/day_strip.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Find a court or a training.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => CourtsCubit(), child: const _ExploreView());
}

class _ExploreView extends StatefulWidget {
  const _ExploreView();

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final _text = TextEditingController();
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    final explore = context.read<ExploreCubit>().state;
    final search = SearchCubit.get(context);
    search.searchController.clear();
    search.chooseSport(explore.sportId);
    search.getSearchData();
    search.getAreas();
    context.read<CourtsCubit>().filterBySport(explore.sportId);
    ChooseSportsCubit.get(context).getSports();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _search(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () {
      SearchCubit.get(context)
        ..searchController.text = text.trim()
        ..getSearchData();
      context.read<CourtsCubit>().search(text.trim());
    });
  }

  void _clear() {
    _typing?.cancel();
    _text.clear();
    final search = SearchCubit.get(context)..clearFilters();
    search.searchController.clear();
    context.read<CourtsCubit>().search('');
    final explore = context.read<ExploreCubit>();
    if (explore.state.sportId == null) {
      search.getSearchData();
    } else {
      explore.changeSport(null);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ExploreCubit, ({ExploreMode mode, int? sportId})>(
        listenWhen: (before, now) => before.sportId != now.sportId,
        listener: (context, explore) {
          SearchCubit.get(context)
            ..chooseSport(explore.sportId)
            ..getSearchData();
          context.read<CourtsCubit>().filterBySport(explore.sportId);
        },
        builder: (context, explore) {
          final courts = explore.mode == ExploreMode.courts;
          return Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Text(context.t('explore.title'))),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: SegmentedTabs<ExploreMode>(
                    values: {
                      ExploreMode.courts: context.t('explore.courts'),
                      ExploreMode.trainings: context.t('explore.trainings'),
                    },
                    selected: explore.mode,
                    onChanged: context.read<ExploreCubit>().changeMode,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _searchField(courts),
                ),
                const SizedBox(height: 12),
                _SportChips(selected: explore.sportId, courtsOnly: courts),
                Expanded(
                    child: courts
                        ? _Courts(onClear: _clear)
                        : _Trainings(onClear: _clear)),
              ],
            ),
          );
        },
      );

  Widget _searchField(bool courts) => TextField(
        controller: _text,
        onChanged: _search,
        textInputAction: TextInputAction.search,
        style: appFont(fontSize: 15, color: Palette.ink),
        decoration: InputDecoration(
          hintText: context
              .t(courts ? 'explore.searchCourts' : 'explore.searchTrainings'),
          hintStyle: appFont(fontSize: 14, color: Palette.inkSoft),
          filled: true,
          fillColor: Palette.paper,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(Symbols.search, color: Palette.inkSoft),
          suffixIcon: courts
              ? null
              : BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, _) => IconButton(
                    tooltip: context.t('explore.filters'),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => const BottomSheetWidget(
                          title: AppStrings.filters, child: FilterWidget()),
                    ),
                    icon: Badge(
                        isLabelVisible: SearchCubit.get(context).hasFilters,
                        backgroundColor: Palette.leaf,
                        child: const Icon(Symbols.tune, color: Palette.ink)),
                  ),
                ),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Corner.control),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Corner.control),
              borderSide: const BorderSide(color: Palette.ink, width: 1.5)),
        ),
      );
}

class _SportChips extends StatelessWidget {
  const _SportChips({required this.selected, required this.courtsOnly});

  final int? selected;
  final bool courtsOnly;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ChooseSportsCubit, ChooseSportsState>(
        builder: (context, _) {
          final all = ChooseSportsCubit.get(context).sportsModel?.data ??
              const <SportData>[];
          final sports = [
            for (final sport in all)
              if (sport.id == selected ||
                  !courtsOnly ||
                  SportVisual.of(id: sport.id, name: sport.name).hasCourts)
                sport
          ]..sort((a, b) =>
              (b.id == selected ? 1 : 0) - (a.id == selected ? 1 : 0));
          Widget chip(String label, int? id, IconData? icon) {
            final active = id == selected;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Semantics(
                selected: active,
                button: true,
                child: Material(
                  color: active ? Palette.ink : Palette.paper,
                  borderRadius: BorderRadius.circular(Corner.chip),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Corner.chip),
                    onTap: () => context.read<ExploreCubit>().changeSport(id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          if (icon != null) ...[
                            Icon(icon,
                                size: 20,
                                color: active ? Palette.lemon : Palette.ink),
                            const SizedBox(width: 6),
                          ],
                          Text(label,
                              style: appFont(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: active ? Palette.paper : Palette.ink)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                chip(context.t('explore.allSports'), null, null),
                for (final sport in sports)
                  chip(sport.name ?? '', sport.id,
                      SportVisual.of(id: sport.id, name: sport.name).icon),
              ],
            ),
          );
        },
      );
}

class _Courts extends StatelessWidget {
  const _Courts({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CourtsCubit, CourtsState>(builder: (context, state) {
        final cubit = context.read<CourtsCubit>();
        if (state.status == LoadStatus.unavailable) {
          return StatusView(
              icon: Symbols.stadium,
              title: context.t('explore.soonTitle'),
              message: context.t('explore.soonText'),
              actionLabel: context.t('home.trainingTitle'),
              onAction: () => context
                  .read<ExploreCubit>()
                  .changeMode(ExploreMode.trainings));
        }
        final today = DateTime.now();
        return Column(
          children: [
            const SizedBox(height: 12),
            DayStrip(
                today: today,
                daysAhead: 30,
                selected: state.date ?? today,
                onSelected: (day) => cubit
                    .chooseDate(DateUtils.isSameDay(day, today) ? null : day)),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingList(itemHeight: 236),
                LoadStatus.failed => StatusView.error(context, cubit.load),
                _ when state.courts.isEmpty => StatusView(
                    icon: Symbols.search_off,
                    title: context.t('explore.noCourts'),
                    message: context.t('explore.noCourtsText'),
                    actionLabel: context.t('explore.clear'),
                    onAction: onClear),
                _ => _PagedList(
                    onRefresh: cubit.load,
                    onEnd: cubit.loadMore,
                    loadingMore: state.loadingMore,
                    items: [
                      for (final court in state.courts)
                        CourtCard(court, date: state.date)
                    ],
                  ),
              },
            ),
          ],
        );
      });
}

class _Trainings extends StatelessWidget {
  const _Trainings({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SearchCubit, SearchState>(builder: (context, _) {
        final cubit = SearchCubit.get(context);
        if (cubit.currentSearchData.isEmpty) {
          return switch (cubit.status) {
            LoadStatus.loading => const LoadingList(itemHeight: 240),
            LoadStatus.failed =>
              StatusView.error(context, () => cubit.getSearchData()),
            _ => StatusView(
                icon: Symbols.search_off,
                title: context.t('explore.noTrainings'),
                message: context.t('explore.noTrainingsText'),
                actionLabel: context.t('explore.clear'),
                onAction: onClear),
          };
        }
        return _PagedList(
          onRefresh: cubit.getSearchData,
          onEnd: () {
            if (cubit.status == LoadStatus.ready &&
                cubit.totalPages >= cubit.page) {
              cubit.getSearchData(isPagination: true);
            }
          },
          loadingMore: cubit.status == LoadStatus.loading,
          items: [
            for (final training in cubit.currentSearchData)
              TrainingCardWidget(
                  isVertical: true, isPast: false, trainingItem: training)
          ],
        );
      });
}

class _PagedList extends StatelessWidget {
  const _PagedList(
      {required this.items,
      required this.onRefresh,
      required this.onEnd,
      required this.loadingMore});

  final List<Widget> items;
  final Future<void> Function() onRefresh;
  final VoidCallback onEnd;
  final bool loadingMore;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (scroll) {
            if (scroll.metrics.axis == Axis.vertical &&
                scroll.metrics.extentAfter < 300) {
              onEnd();
            }
            return false;
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: items.length + (loadingMore ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) =>
                index < items.length ? items[index] : const LoadingBlock(),
          ),
        ),
      );
}

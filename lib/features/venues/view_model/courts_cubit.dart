import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// [unavailable] means the server does not offer this yet.
enum LoadStatus { loading, ready, failed, unavailable }

class CourtsState {
  const CourtsState({
    this.status = LoadStatus.loading,
    this.courts = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.sportId,
    this.search = '',
    this.date,
  });

  final LoadStatus status;
  final List<Court> courts;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final int? sportId;
  final String search;

  /// Day the free times are for; null means today at the venue.
  final DateTime? date;
}

/// The list of courts with its filters.
class CourtsCubit extends Cubit<CourtsState> {
  CourtsCubit([this._api = const VenuesApi()]) : super(const CourtsState());

  final VenuesApi _api;
  int _request = 0;

  Future<void> load() => _load(state.sportId, state.search, state.date);

  Future<void> filterBySport(int? sportId) =>
      _load(sportId, state.search, state.date);

  Future<void> search(String text) => _load(state.sportId, text, state.date);

  Future<void> chooseDate(DateTime? date) =>
      _load(state.sportId, state.search, date);

  Future<void> _load(int? sportId, String search, DateTime? date) async {
    // An older, slower answer must not replace the newest filters.
    final request = ++_request;
    CourtsState next(LoadStatus status, [CourtPage? page]) => CourtsState(
        status: status,
        courts: page?.courts ?? const [],
        page: page?.page ?? 0,
        hasMore: page?.hasMore ?? false,
        sportId: sportId,
        search: search,
        date: date);
    emit(next(LoadStatus.loading));
    try {
      final page =
          await _api.courts(sportId: sportId, search: search, date: date);
      if (request == _request && !isClosed) emit(next(LoadStatus.ready, page));
    } catch (error) {
      final missing = error is VenuesException && error.status == 404;
      if (request == _request && !isClosed) {
        emit(next(missing ? LoadStatus.unavailable : LoadStatus.failed));
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (!current.hasMore || current.loadingMore) return;
    final request = _request;
    CourtsState next(List<Court> courts, int page, bool more, bool loading) =>
        CourtsState(
            status: LoadStatus.ready,
            courts: courts,
            page: page,
            hasMore: more,
            loadingMore: loading,
            sportId: current.sportId,
            search: current.search,
            date: current.date);
    emit(next(current.courts, current.page, true, true));
    try {
      final page = await _api.courts(
          sportId: current.sportId,
          search: current.search,
          date: current.date,
          page: current.page + 1);
      if (request == _request && !isClosed) {
        emit(next([...current.courts, ...page.courts], page.page, page.hasMore,
            false));
      }
    } catch (_) {
      if (request == _request && !isClosed) {
        emit(next(current.courts, current.page, true, false));
      }
    }
  }
}

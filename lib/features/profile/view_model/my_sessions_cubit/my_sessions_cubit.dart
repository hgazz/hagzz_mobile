import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:bookit/core/util/models/api_models/training_model/training_model.dart';
import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'my_sessions_state.dart';

/// Courts and trainings the player has booked.
class MySessionsCubit extends Cubit<MySessionsState> {
  MySessionsCubit([this._api = const VenuesApi()])
      : super(const MySessionsState());

  static MySessionsCubit get(context) => BlocProvider.of(context);

  final VenuesApi _api;
  int _request = 0;

  Future<void> load() async {
    if (CachedVariables.token == null) return;
    final request = ++_request;
    if (state.status == LoadStatus.failed) emit(const MySessionsState());
    var incomplete = false;

    Future<T?> attempt<T>(Future<T> Function() send) async {
      try {
        return await send();
      } on VenuesException catch (error) {
        // 404: this server does not offer courts yet, so nothing is missing.
        if (error.status != 404) incomplete = true;
      } catch (_) {
        incomplete = true;
      }
      return null;
    }

    final (courts, trainings) =
        await (attempt(_api.bookings), attempt(_trainings)).wait;
    if (request != _request || isClosed) return;
    final nothing = courts == null && trainings == null;
    emit(MySessionsState(
      status: nothing ? LoadStatus.failed : LoadStatus.ready,
      upcomingCourts: courts?.upcoming ?? const [],
      pastCourts: courts?.past ?? const [],
      upcomingTrainings: trainings?.upcoming ?? const [],
      pastTrainings: trainings?.past ?? const [],
      incomplete: incomplete,
    ));
  }

  Future<void> cancelCourt(CourtBooking booking) async {
    await _api.cancel(booking.id);
    await load();
  }

  Future<({List<TrainingModel> upcoming, List<TrainingModel> past})>
      _trainings() async {
    final upcoming = <int, TrainingModel>{};
    final past = <int, TrainingModel>{};
    var page = 1, pages = 1;
    for (; page <= pages && page <= 20; page++) {
      final response = await DioHelper.getData(
          url: EndPoints.mySessions,
          token: CachedVariables.token,
          query: {'page': page});
      if (response.statusCode != 200) {
        throw StateError('Bookings answered ${response.statusCode}');
      }
      final data = response.data['data'];
      void read(String key, Map<int, TrainingModel> into) {
        for (final join in data[key] as List? ?? const []) {
          if (join['training'] == null) continue;
          final training = TrainingModel.fromJson(join['training']);
          into[training.id ?? 0] = training;
        }
      }

      read('upcoming_joins', upcoming);
      read('past_joins', past);
      for (final key in ['totalPages_upcoming', 'totalPages_past']) {
        final total = data[key] as int? ?? 1;
        if (total > pages) pages = total;
      }
    }
    return (upcoming: upcoming.values.toList(), past: past.values.toList());
  }
}

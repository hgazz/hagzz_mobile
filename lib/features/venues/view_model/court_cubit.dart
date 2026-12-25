import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CourtState {
  const CourtState({
    required this.date,
    this.status = LoadStatus.loading,
    this.court,
    this.day,
    this.selection,
    this.booking = false,
  });

  final LoadStatus status;
  final Court? court;
  final DateTime date;
  final CourtDay? day;
  final SlotSelection? selection;

  /// A booking is being sent.
  final bool booking;
}

/// One court: its free times on a day and the time the player picks.
class CourtCubit extends Cubit<CourtState> {
  CourtCubit(this.courtId,
      {Court? court,
      DateTime? date,
      DateTime? startsAt,
      VenuesApi api = const VenuesApi()})
      : _api = api,
        _wanted = startsAt,
        super(CourtState(
            court: court, date: _dayOf(date ?? startsAt ?? DateTime.now())));

  final int courtId;
  final VenuesApi _api;

  /// Time tapped on the previous screen, selected once the day is loaded.
  DateTime? _wanted;
  int _request = 0;

  static DateTime _dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> load() => chooseDate(state.date);

  Future<void> chooseDate(DateTime date) async {
    final request = ++_request;
    emit(CourtState(court: state.court, date: _dayOf(date), day: state.day));
    try {
      final court = state.court ?? await _api.court(courtId);
      final day = await _api.day(courtId, date);
      if (request != _request || isClosed) return;
      final start = day.slots
          .indexWhere((slot) => slot.isAvailable && slot.startsAt == _wanted);
      _wanted = null;
      emit(CourtState(
          status: LoadStatus.ready,
          court: court,
          date: _dayOf(date),
          day: day,
          selection: start < 0 ? null : SlotSelection.at(day.slots, start)));
    } catch (_) {
      if (request != _request || isClosed) return;
      emit(CourtState(
          status: LoadStatus.failed,
          court: state.court,
          date: _dayOf(date),
          day: state.day));
    }
  }

  void select(int index) {
    if (state.booking) return;
    final slots = state.day?.slots;
    if (slots == null || !slots[index].isAvailable) return;
    final again = state.selection?.start == index;
    _change(again ? null : SlotSelection.at(slots, index));
  }

  void extend() => _change(state.selection?.extended());

  void shorten() => _change(state.selection?.shortened());

  void _change(SlotSelection? selection, {bool booking = false}) =>
      emit(CourtState(
          status: state.status,
          court: state.court,
          date: state.date,
          day: state.day,
          selection: selection,
          booking: booking));

  /// Sends the booking. When it is refused the times are loaded again, because
  /// somebody else may have taken them.
  Future<CourtBooking> book() async {
    final selection = state.selection!;
    _change(selection, booking: true);
    try {
      final booking = await _api.book(courtId, selection);
      if (!isClosed) await load();
      return booking;
    } catch (_) {
      if (!isClosed) {
        _change(selection);
        await load();
      }
      rethrow;
    }
  }
}

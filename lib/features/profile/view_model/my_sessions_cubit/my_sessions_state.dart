part of 'my_sessions_cubit.dart';

/// Everything a player booked. A request that failed leaves its part out and
/// sets [incomplete], so one broken list never hides the other.
class MySessionsState {
  const MySessionsState({
    this.status = LoadStatus.loading,
    this.upcomingCourts = const [],
    this.pastCourts = const [],
    this.upcomingTrainings = const [],
    this.pastTrainings = const [],
    this.incomplete = false,
  });

  final LoadStatus status;
  final List<CourtBooking> upcomingCourts;
  final List<CourtBooking> pastCourts;
  final List<TrainingModel> upcomingTrainings;
  final List<TrainingModel> pastTrainings;
  final bool incomplete;
}

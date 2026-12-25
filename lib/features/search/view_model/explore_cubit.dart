import 'package:flutter_bloc/flutter_bloc.dart';

enum ExploreMode { courts, trainings }

/// What the Explore tab shows; other screens set it before opening the tab.
class ExploreCubit extends Cubit<({ExploreMode mode, int? sportId})> {
  ExploreCubit() : super((mode: ExploreMode.courts, sportId: null));

  void show(ExploreMode mode, {int? sportId}) =>
      emit((mode: mode, sportId: sportId));

  void changeMode(ExploreMode mode) =>
      emit((mode: mode, sportId: state.sportId));

  void changeSport(int? sportId) => emit((mode: state.mode, sportId: sportId));
}

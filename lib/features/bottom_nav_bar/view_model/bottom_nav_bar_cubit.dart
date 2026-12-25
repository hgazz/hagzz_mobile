import 'package:flutter_bloc/flutter_bloc.dart';

import 'bottom_nav_bar_state.dart';

class BottomNavBarCubit extends Cubit<BottomNavBarState> {
  BottomNavBarCubit() : super(BottomNavBarInitial());

  static BottomNavBarCubit get(context) => BlocProvider.of(context);

  static const home = 0;
  static const explore = 1;
  static const bookings = 2;
  static const account = 3;

  int currentIndex = home;

  void changeIndex(int index) {
    currentIndex = index;
    emit(ChangeBottomNavBarState());
  }
}

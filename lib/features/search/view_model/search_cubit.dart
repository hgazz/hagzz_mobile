import 'package:bookit/core/helper/analytics/analytics_service.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/core/util/models/api_models/training_model/training_model.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:bookit/features/search/model/all_area_response_model.dart';
import 'package:bookit/features/search/model/explore_response_model.dart';
import 'package:bookit/features/search/model/local_model/search_body_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/local_model/sports_choose_model/sports_choose_model.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(SearchInitial());

  static SearchCubit get(context) => BlocProvider.of(context);

  //sports filters

  List<SportsChooseModel> selectedSportsFilters = [];

  void changeSelectedSportsFilters(SportsChooseModel data) {
    if (selectedSportsFilters.contains(data)) {
      selectedSportsFilters.remove(data);
    } else {
      selectedSportsFilters.add(data);
    }
    emit(ChangeSelectedSportsFiltersSuccessState());
  }

  /// Shows one sport, or all of them when [id] is null.
  void chooseSport(int? id) => selectedSportsFilters = [
        if (id != null) SportsChooseModel(id: id, image: ''),
      ];

  bool get hasFilters =>
      selectedQuickFilters.isNotEmpty ||
      selectedAreasFiltersIds.isNotEmpty ||
      !selectedLevelFilters.contains(0) ||
      !selectedAgeGroupFilters.contains(0) ||
      selectedGenderFilterIndex != 0 ||
      startDate.isNotEmpty;

  // quick filters
  List<String> quickFilters = [
    AppStrings.nearMeSearch,
    AppStrings.startSoon,
    AppStrings.almostFull,
  ];
  List<String> quickFiltersWithoutAuth = [
    AppStrings.startSoon,
    AppStrings.almostFull,
  ];

  List<int> selectedQuickFilters = [];

  void changeSelectedQuickFiltersByValue(String value) {
    // The request is built from positions in [quickFilters], also for guests.
    final index = quickFilters.indexOf(value);
    if (selectedQuickFilters.contains(index)) {
      selectedQuickFilters.remove(index);
    } else {
      selectedQuickFilters.add(index);
    }
    emit(ChangeSelectedQuickFilterSuccessState());
  }

  void changeSelectedQuickFilters(int index) {
    if (selectedQuickFilters.contains(index)) {
      selectedQuickFilters.remove(index);
    } else {
      selectedQuickFilters.add(index);
    }
    emit(ChangeSelectedQuickFilterSuccessState());
  }

  // areas filters
  // getting all areas from the api

  List<AreaModel> areasFilters = [];

  Future<void> getAreas() async {
    areasFilters = [];
    if (areasFilters.isNotEmpty) {
      return;
    }

    emit(GetAreasLoadingState());
    final response = await DioHelper.getData(
        url: EndPoints.allArea, token: CachedVariables.token);
    if (response.statusCode == 200) {
      var responseModel = AllAreaResponseModel.fromJson(response.data);
      areasFilters = responseModel.data ?? [];
      emit(GetAreasSuccessState());
    } else {
      emit(GetAreasErrorState());
    }
  }

  List<int> selectedAreasFilters = [];
  List<int> selectedAreasFiltersIds = [];

  void changeSelectedAreasFilters(int index) {
    var id = areasFilters[index].id ?? 0;
    if (selectedAreasFilters.contains(index)) {
      selectedAreasFilters.remove(index);
      selectedAreasFiltersIds.remove(id);
    } else {
      selectedAreasFilters.add(index);
      selectedAreasFiltersIds.add(id);
    }
    emit(ChangeSelectedAreasFiltersSuccessState());
  }

  // Level filters
  List<String> levelFilters = [
    AppStrings.allLevels,
    AppStrings.beginner,
    AppStrings.intermediate,
    AppStrings.advanced,
  ];

  List<int> selectedLevelFilters = [0];

  void changeSelectedLevelFilters(int index) {
    if (index == 0) {
      selectedLevelFilters.clear();
      selectedLevelFilters.add(index);
      emit(ChangeSelectedAreasFiltersSuccessState());
      return;
    } else if (selectedLevelFilters.contains(0)) {
      selectedLevelFilters.remove(0);
    }
    if (selectedLevelFilters.contains(index)) {
      selectedLevelFilters.remove(index);
    } else {
      selectedLevelFilters.add(index);
    }
    emit(ChangeSelectedLevelFiltersSuccessState());
  }

  // Age group filters
  List<String> ageGroupFilters = [
    AppStrings.allAges,
    AppStrings.kids,
    AppStrings.junior,
    AppStrings.adult,
  ];

  List<int> selectedAgeGroupFilters = [0];

  void changeSelectedAgeGroupFilters(int index) {
    if (index == 0) {
      selectedAgeGroupFilters.clear();
      selectedAgeGroupFilters.add(index);
      emit(ChangeSelectedAreasFiltersSuccessState());
      return;
    } else if (selectedAgeGroupFilters.contains(0)) {
      selectedAgeGroupFilters.remove(0);
    }
    if (selectedAgeGroupFilters.contains(index)) {
      selectedAgeGroupFilters.remove(index);
    } else {
      selectedAgeGroupFilters.add(index);
    }
    emit(ChangeSelectedAgeGroupFiltersSuccessState());
  }

  // gender filters
  List<String> genderFilters = [
    AppStrings.all,
    AppStrings.men,
    AppStrings.women,
  ];

  int selectedGenderFilterIndex = 0;

  void changeSelectedGenderFilter(int index) {
    selectedGenderFilterIndex = index;
    emit(ChangeSelectedGenderFilterSuccessState());
  }

  void changeSelectedGenderFilterByValue(String value) {
    selectedGenderFilterIndex = genderFilters.indexOf(value);
    emit(ChangeSelectedGenderFilterSuccessState());
  }

  //days filters
  List<String> daysFilters = [
    AppStrings.selectDateRange,
  ];

  List<int> selectedDaysFilters = [];
  String startDate = '';
  String endDate = '';

  void changeSelectedDaysFilters(int index) {
    if (startDate.isEmpty && endDate.isEmpty) {
      selectedDaysFilters.remove(index);
    } else {
      selectedDaysFilters.add(index);
    }
    emit(ChangeSelectedDaysFiltersSuccessState());
  }

  //clear filters
  void clearFilters() {
    selectedQuickFilters = [];
    selectedAreasFilters = [];
    selectedAreasFiltersIds = [];
    selectedSportsFilters = [];
    selectedLevelFilters = [0];
    selectedAgeGroupFilters = [0];
    selectedGenderFilterIndex = 0;
    selectedDaysFilters = [];
    startDate = '';
    endDate = '';
    daysFilters[0] = AppStrings.selectDateRange;
    emit(ChangeSelectedQuickFilterSuccessState());
  }

  // api integration
  List<TrainingModel> currentSearchData = [];

  TextEditingController searchController = TextEditingController();

  int page = 1;
  int totalPages = 0;

  LoadStatus status = LoadStatus.loading;
  int _request = 0;

  // getting search data from the api by filters
  Future<void> getSearchData({bool isPagination = false}) async {
    // An older, slower answer must not mix with the newest filters.
    final request = ++_request;
    status = LoadStatus.loading;
    emit(GetDefaultSearchDataLoadingState());
    List<int> sportsFilter = [];
    selectedSportsFilters.forEach((element) {
      sportsFilter.add(element.id);
    });
    var searchBodyModel = SearchBodyModel(
      searchText: searchController.text,
      selectedQuickFilters: selectedQuickFilters,
      selectedAreasFilters: selectedAreasFiltersIds,
      selectedLevelFilters: selectedLevelFilters,
      selectedAgeGroupFilters: selectedAgeGroupFilters,
      selectedGenderFilterIndex: selectedGenderFilterIndex,
      startDate: startDate,
      endDate: endDate,
      selectedSportsFilters: sportsFilter,
    );
    if (!isPagination) {
      currentSearchData.clear();
      page = 1;
      totalPages = 0;
      if (searchController.text.isNotEmpty) {
        AnalyticsService.logSearch(searchTerm: searchController.text);
      }
    }
    await DioHelper.postData(
      url: EndPoints.explore,
      token: CachedVariables.token,
      data: searchBodyModel.toJson(),
      query: {"page": page},
    ).then((value) {
      if (request != _request) return;
      if (value.statusCode == 200) {
        status = LoadStatus.ready;
        var responseModel = ExploreResponseModel.fromJson(value.data);
        currentSearchData.addAll(responseModel.data?.trainings ?? []);

        final seen = <int?>{};
        currentSearchData.retainWhere((training) => seen.add(training.id));
        totalPages = responseModel.data?.totalPages ?? 0;
        page++;
        emit(GetDefaultSearchDataSuccessState());
      } else {
        status = LoadStatus.failed;
        emit(GetDefaultSearchDataErrorState(error: '${value.statusCode}'));
      }
    }).catchError((error) {
      if (request != _request) return;
      status = LoadStatus.failed;
      emit(GetDefaultSearchDataErrorState(error: error.toString()));
    });
  }
}

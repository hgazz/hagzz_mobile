import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:bookit/core/util/constants/app_functions/app_functions.dart';
import 'package:bookit/core/util/models/api_models/api_response_models/default_response_model/default_response_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  static ProfileCubit get(context) => BlocProvider.of(context);

  bool isEnglish = false;

  changeLanguage({required bool isEnglish}) {
    this.isEnglish = isEnglish;
    emit(ChangeLanguageSuccessState(isEnglish: isEnglish));
  }

  Future<void> setLanguage() async {
    AppFunctions.logPrint(message: "Language : ${CachedVariables.lang}");
    isEnglish = CachedVariables.lang == "en" ? true : false;

    emit(SetLanguageSuccessState());
  }

  /// Whether the language was saved.
  Future<bool> sendLanguage({required bool isEnglish}) async {
    // Only accounts have a language on the server.
    if (CachedVariables.token != null) {
      try {
        final value = await DioHelper.postData(
            url: EndPoints.language,
            data: {"lang": isEnglish ? "en" : "ar"},
            token: CachedVariables.token);
        if (value.statusCode != 200) {
          emit(SendLanguageErrorState(
              error: DefaultResponseModel.fromJson(value.data).message ?? ""));
          return false;
        }
      } catch (error) {
        emit(SendLanguageErrorState(error: error.toString()));
        return false;
      }
    }
    this.isEnglish = isEnglish;
    emit(SendLanguageSuccessState(isEnglish: isEnglish));
    return true;
  }
}

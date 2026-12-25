import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/core/helper/dio/end_points.dart';
import 'package:bookit/core/util/constants/app_functions/app_functions.dart';
import 'package:bookit/core/util/models/api_models/api_response_models/default_response_model/default_response_model.dart';
import 'package:bookit/core/util/models/api_models/error_response_model/error_response_model.dart';
import 'package:bookit/features/session/model/enum_model/enum_details_models.dart';
import 'package:bookit/features/session/model/training_details_response_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/payment_data_model/payment_data_model.dart';

part 'session_state.dart';

class GeideaPayment {
  const GeideaPayment(this.reference, this.url);

  final String reference;
  final String url;
}

enum GeideaResult { paid, unpaid, refundDue, unknown }

class SessionCubit extends Cubit<SessionState> {
  SessionCubit() : super(SessionInitial());

  static SessionCubit get(context) => BlocProvider.of(context);

  // integration with the backend
  TrainingDetailsResponseModel? trainingDetailsResponseModel;

  bool? isFav;
  List<String> outcomes = [];

  Future<void> getTrainingDetailsById({required int id}) async {
    trainingDetailsResponseModel = null;
    isFav = null;
    emit(GetTrainingDetailsByIdLoadingState());
    await DioHelper.getData(
      url: EndPoints.trainingDetails(id: id),
      token: CachedVariables.token,
    ).then((value) {
      if (value.statusCode == 200) {
        trainingDetailsResponseModel =
            TrainingDetailsResponseModel.fromJson(value.data);
        isFav = trainingDetailsResponseModel?.data?.training?.isFav ?? false;
        AppFunctions.logPrint(
            message: "Joinssss: ${trainingDetailsResponseModel?.data?.joins}");
        emit(GetTrainingDetailsByIdSuccessState());
      } else {
        DefaultResponseModel model = DefaultResponseModel.fromJson(value.data);
        emit(GetTrainingDetailsByIdErrorState(model.message ?? ''));
      }
    }).catchError((error) {
      AppFunctions.logPrint(message: "Error: ${error.toString()}");
      emit(GetTrainingDetailsByIdErrorState(error.toString()));
    });
  }

  // join the training session
  /// Books a training that is paid for at the academy.
  void joinPayingAtAcademy() =>
      emit(BuildPaymentSdkSuccessState(orderId: 'at_academy', invoiceId: ''));

  Future<bool> joinTrainingSession(
      String invoiceId, String orderId, Training training) async {
    emit(JoinTrainingSessionLoadingState());
    bool isJoined = trainingDetailsResponseModel?.data?.isJoined ?? false;
    final CancelToken cancelToken = CancelToken();
    if (isClosed) {
      cancelToken.cancel();
    }
    await DioHelper.postData(
      url: EndPoints.addJoin,
      token: CachedVariables.token,
      cancelToken: cancelToken,
      data: {
        'training_id': training.id,
        'price': training.finalPrice,
        'invoice_id': invoiceId,
        'payment_status': training.payAtAcademy ? 'Pending' : 'Paid',
        if (!training.payAtAcademy) 'payment_order_id': orderId,
      },
    ).then((value) {
      if (isClosed) {
        cancelToken.cancel();
      }
      if (value.statusCode == 200) {
        isJoined = true;
        emit(JoinTrainingSessionSuccessState());
      } else {
        errorMessage = value.data['message'];

        emit(JoinTrainingSessionErrorState(value.data['message']));
        return false;
      }
    }).catchError((error) {
      if (isClosed) {
        cancelToken.cancel();
      }
      if (!isClosed) {
        emit(JoinTrainingSessionErrorState(error.toString()));
      }
    });
    return isJoined;
  }

  changeFavValue({required bool value}) {
    isFav = value;
    trainingDetailsResponseModel?.data?.training?.isFav = value;
    AppFunctions.logPrint(message: "Changed Value : $isFav");
    emit(ChangeFavValueSuccessState());
  }

  String? errorMessage;

  /// Opens a payment on Geidea's page.
  Future<void> startGeideaPayment(int trainingId) async {
    errorMessage = null;
    emit(BuildPaymentSdkLoadingState());
    try {
      final response = await DioHelper.postData(
          url: EndPoints.trainingPayments,
          token: CachedVariables.token,
          data: {'training_id': trainingId});
      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (!isClosed) {
          emit(OpenGeideaPaymentState(
              GeideaPayment(data['reference'], data['url'])));
        }
        return;
      }
      errorMessage = response.data['message'];
    } catch (_) {}
    if (!isClosed) {
      emit(BuildPaymentSdkErrorState(error: errorMessage ?? ''));
    }
  }

  /// Asks the server whether Geidea received the money. It can take a moment
  /// to be known, so it is asked again while [wait] allows.
  Future<GeideaResult> confirmGeideaPayment(String reference,
      {int attempts = 5, Duration wait = const Duration(seconds: 2)}) async {
    var result = GeideaResult.unknown;
    for (var attempt = 0; attempt < attempts; attempt++) {
      if (attempt > 0) await Future.delayed(wait);
      try {
        final response = await DioHelper.postData(
            url: EndPoints.confirmTrainingPayment(reference),
            token: CachedVariables.token);
        result = switch (response.data['data']?['status']) {
          'paid' => GeideaResult.paid,
          'pending' => GeideaResult.unpaid,
          'refund_due' => GeideaResult.refundDue,
          _ => GeideaResult.unknown,
        };
      } catch (_) {
        result = GeideaResult.unknown;
      }
      if (result == GeideaResult.paid || result == GeideaResult.refundDue) {
        break;
      }
    }
    return result;
  }

  void paymentFailed(String message) {
    errorMessage = message;
    emit(BuildPaymentSdkErrorState(error: message));
  }

  Future<void> cancelJoin({required String reason}) async {
    emit(CancelBookingLoadingState());
    await DioHelper.postData(
            url: EndPoints.cancelJoin,
            data: {
              "id": trainingDetailsResponseModel?.data?.training?.id,
              "reason": reason
            },
            token: CachedVariables.token)
        .then((value) {
      if (value.data["status"] == 200) {
        emit(CancelBookingSuccessState());
      } else {
        ErrorResponseModel model = ErrorResponseModel.fromJson(value.data);
        emit(CancelBookingErrorState(error: model));
      }
    }).catchError((error) {
      emit(CancelBookingErrorState(
          error: ErrorResponseModel(message: error.toString())));
    });
  }

  bool isDrag = true;

  void changeDraggableState({
    required bool isDraggable,
  }) {
    isDrag = isDraggable;
    emit(ChangeDraggableStateSuccessState());
  }

  PaymentModel? paymentData;

  Future<void> getPayment({required int id}) async {
    paymentData = null;
    emit(GetPaymentDataLoadingState());
    await DioHelper.postData(
        url: EndPoints.payment,
        token: CachedVariables.token,
        data: {"training_id": id}).then((value) {
      if (value.statusCode == 200 && value.data["status"] == null) {
        paymentData = PaymentModel.fromJson(value.data);
        emit(GetPaymentDataSuccessState());
      } else if (value.data["status"] == 400 && value.data["status"] != null) {
        errorMessage = value.data["errors"] != null
            ? value.data["errors"]["price"]
            : "Something went wrong";
        emit(GetPaymentDataErrorState(
            error: ErrorResponseModel(
                message: value.data["errors"] != null
                    ? value.data["errors"]["price"]
                    : "Something went wrong")));
      } else {
        emit(GetPaymentDataErrorState(
            error: ErrorResponseModel(message: value.data["message"])));
      }
    }).catchError((error) {
      emit(GetPaymentDataErrorState(
          error: ErrorResponseModel(message: error.toString())));
    });
  }
}

import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/session/model/training_details_response_model.dart';
import 'package:bookit/features/session/view_model/session_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Training training(Map<String, dynamic> json) =>
      Training.fromJson({'id': 1, 'price': 1500, 'discount_price': 0, ...json});

  test('the server decides the currency and how to pay', () {
    final cairo = training({'currency': 'EGP', 'payment_method': 'at_academy'});
    final doha = training({'currency': 'QAR', 'payment_method': 'online'});
    expect((cairo.currency, cairo.payAtAcademy), ('EGP', true));
    expect((doha.currency, doha.payAtAcademy), ('QAR', false));
  });

  test('a training paid for at the academy is never sent as paid', () async {
    DioHelper.init();
    Map? sent;
    DioHelper.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(onRequest: (options, handler) {
        sent = options.data as Map;
        handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: const {}));
      }));
    final cubit = SessionCubit();
    expect(
        await cubit.joinTrainingSession(
            '', 'x', training({'payment_method': 'at_academy'})),
        isTrue);
    expect(sent!['payment_status'], 'Pending');
    expect(sent!.containsKey('payment_order_id'), isFalse);

    await cubit.joinTrainingSession(
        'i', 'o', training({'payment_method': 'online'}));
    expect(sent!['payment_status'], 'Paid');
    expect(sent!['payment_order_id'], 'o');
  });
}

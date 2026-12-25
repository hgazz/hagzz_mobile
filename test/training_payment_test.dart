import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/session/model/training_details_response_model.dart';
import 'package:bookit/features/session/view/payment_web_view_screen/geidea_payment_screen.dart';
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

  group('Geidea', () {
    late List<Map<String, dynamic>> answers;
    late List<String> asked;
    setUp(() {
      asked = [];
      DioHelper.init();
      DioHelper.dio.interceptors
        ..clear()
        ..add(InterceptorsWrapper(onRequest: (options, handler) {
          asked.add(options.path);
          final answer =
              answers.length > 1 ? answers.removeAt(0) : answers.single;
          handler.resolve(Response(
              requestOptions: options,
              statusCode: answer['code'] ?? 200,
              data: answer));
        }));
    });

    Map<String, dynamic> status(String value) => {
          'data': {'status': value}
        };
    Future<GeideaResult> confirm() => SessionCubit()
        .confirmGeideaPayment('r-1', attempts: 3, wait: Duration.zero);

    test('opens the page the server made', () async {
      expect(training({'payment_method': 'geidea'}).payWithGeidea, isTrue);
      answers = [
        {
          'data': {'reference': 'r-1', 'url': 'https://pay'}
        }
      ];
      final cubit = SessionCubit();
      final opened =
          cubit.stream.firstWhere((s) => s is OpenGeideaPaymentState);
      await cubit.startGeideaPayment(1);
      final payment = (await opened as OpenGeideaPaymentState).payment;
      expect((payment.reference, payment.url), ('r-1', 'https://pay'));
      expect(asked, ['training-payments']);
    });

    test('says why a payment cannot start', () async {
      answers = [
        {'code': 400, 'message': 'full'}
      ];
      final cubit = SessionCubit();
      final failed = expectLater(
          cubit.stream,
          emitsInOrder([
            isA<BuildPaymentSdkLoadingState>(),
            isA<BuildPaymentSdkErrorState>()
          ]));
      await cubit.startGeideaPayment(1);
      await failed;
      expect(cubit.errorMessage, 'full');
    });

    test('only the server decides that it is paid', () async {
      answers = [status('pending'), status('paid')];
      expect(await confirm(), GeideaResult.paid);
      answers = [status('pending')];
      expect(await confirm(), GeideaResult.unpaid);
      answers = [status('refund_due')];
      expect(await confirm(), GeideaResult.refundDue);
      answers = [
        {'code': 502, 'message': 'x'}
      ];
      expect(await confirm(), GeideaResult.unknown);
    });

    test('knows the return page', () {
      expect(
          GeideaPaymentScreen.isReturn(
              'https://api.hagzz.el7lm.com/api/geidea/return?responseCode=000'),
          isTrue);
      expect(
          GeideaPaymentScreen.isReturn(
              'https://www.merchant.geidea.net/hpp/checkout/?r=/geidea/return'),
          isFalse);
    });
  });
}

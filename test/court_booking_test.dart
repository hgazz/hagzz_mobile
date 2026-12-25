import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view/court_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

final _day = DateTime(2030, 1, 6);

/// Half-hour slots from 10:00; the characters say free (f) or booked (b).
List<CourtSlot> slots(String pattern) => [
      for (var i = 0; i < pattern.length; i++)
        CourtSlot(
            startsAt: _day.add(Duration(hours: 10, minutes: 30 * i)),
            endsAt: _day.add(Duration(hours: 10, minutes: 30 * (i + 1))),
            status:
                pattern[i] == 'f' ? SlotStatus.available : SlotStatus.booked)
    ];

const _court = Court(
    id: 7,
    name: 'Padel court 1',
    slotMinutes: 30,
    hourlyPrice: 400,
    currency: 'EGP',
    venueName: 'Smash Padel');

class _FakeApi extends VenuesApi {
  _FakeApi({this.refusal});

  final VenuesException? refusal;
  final booked = <SlotSelection>[];

  @override
  Future<Court> court(int id) async => _court;

  @override
  Future<CourtDay> day(int courtId, DateTime date) async =>
      CourtDay(slots('fffbff'), _day, 30);

  @override
  Future<CourtBooking> book(int courtId, SlotSelection selection) async {
    if (refusal != null) throw refusal!;
    booked.add(selection);
    return CourtBooking(
        id: 1,
        reference: 'V-TEST-1',
        status: 'confirmed',
        startsAt: selection.startsAt,
        endsAt: selection.endsAt,
        total: _court.priceFor(selection.minutes),
        remaining: _court.priceFor(selection.minutes),
        canCancel: true,
        court: _court);
  }
}

Future<void> _open(WidgetTester tester, VenuesApi api) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  rootBundle.clear();
  SharedPreferences.setMockInitialValues({});
  await tester.runAsync(EasyLocalization.ensureInitialized);
  await tester.pumpWidget(EasyLocalization(
    supportedLocales: const [Locale('en')],
    path: 'assets/lang',
    fallbackLocale: const Locale('en'),
    child: Builder(
        builder: (context) => MaterialApp(
            theme: buildAppTheme(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: CourtScreen(courtId: 7, court: _court, api: api))),
  ));
  await tester
      .runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
  await tester.pumpAndSettle();
}

Finder _slot(int index) => find
    .byKey(Key('slot-${slots('ffffff')[index].startsAt.toIso8601String()}'));

void main() {
  tearDown(() => CachedVariables.token = null);

  group('SlotSelection', () {
    test('takes an hour when it is free', () {
      final selection = SlotSelection.at(slots('ffff'), 0);
      expect(selection.minutes, 60);
      expect(selection.extended().minutes, 90);
      expect(selection.shortened().minutes, 30);
    });

    test('never runs into a booked slot', () {
      final selection = SlotSelection.at(slots('fffbff'), 2);
      expect(selection.minutes, 30);
      expect(selection.canExtend, isFalse);
      expect(selection.extended().minutes, 30);
    });

    test('keeps at least one slot', () {
      final selection = SlotSelection.at(slots('fb'), 0);
      expect(selection.canShorten, isFalse);
      expect(selection.shortened().count, 1);
    });
  });

  test('class days are read in any case', () {
    expect(WeekStrip.parse(['saturday', 'Sunday', 'monday']), {6, 7, 1});
    expect(WeekStrip.parse(null), isEmpty);
    expect(WeekStrip.parse(['?']), isEmpty);
  });

  test('values open to everyone are recognised', () {
    for (final value in ['All', 'Both', 'Any_Level', 'الكل']) {
      expect(isForEveryone(value), isTrue, reason: value);
    }
    expect(isForEveryone('Beginner'), isFalse);
    expect(isForEveryone(null), isFalse);
  });

  test('sports are recognised in both languages', () {
    expect(SportVisual.of(name: 'Padel').hasCourts, isTrue);
    expect(SportVisual.of(name: 'بادل').court,
        SportVisual.of(name: 'Padel').court);
    expect(SportVisual.of(name: 'something new'), SportVisual.unknown);
  });

  testWidgets('books the chosen time and shows its reference', (tester) async {
    CachedVariables.token = 'token';
    final api = _FakeApi();
    await _open(tester, api);
    await tester.tap(_slot(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-court')));
    await tester.pumpAndSettle();
    expect(api.booked, isEmpty, reason: 'nothing is booked before confirming');
    await tester.tap(find.byKey(const Key('confirm-booking')));
    await tester.pumpAndSettle();
    expect(api.booked.single.minutes, 60);
    expect(api.booked.single.startsAt, _day.add(const Duration(hours: 10)));
    expect(find.text('V-TEST-1'), findsOneWidget);
  });

  testWidgets('a time taken meanwhile is refused with a new choice',
      (tester) async {
    CachedVariables.token = 'token';
    await _open(
        tester,
        _FakeApi(
            refusal: const VenuesException(
                message: 'Just taken', status: 409, reason: 'slot_taken')));
    await tester.tap(_slot(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-court')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-booking')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Just taken'), findsOneWidget);
    expect(find.byKey(const Key('book-court')), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a booked slot cannot be chosen', (tester) async {
    CachedVariables.token = 'token';
    await _open(tester, _FakeApi());
    await tester.tap(_slot(3), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('book-court')), findsNothing);
  });

  testWidgets('a guest is asked to sign in and nothing is booked',
      (tester) async {
    final api = _FakeApi();
    await _open(tester, api);
    await tester.tap(_slot(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('book-court')));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byKey(const Key('confirm-booking')), findsNothing);
    expect(api.booked, isEmpty);
  });
}

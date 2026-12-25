import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/dio/dio_helper.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

/// Why a court request failed. [message] is written by the server in the
/// language of the player and can be shown as it is.
class VenuesException implements Exception {
  const VenuesException({this.message, this.status, this.reason});

  final String? message;
  final int? status;
  final String? reason;

  bool get needsSignIn => status == 401;

  @override
  String toString() => 'VenuesException($status, $reason)';
}

class CourtPage {
  const CourtPage(this.courts, this.page, this.totalPages);

  final List<Court> courts;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

class CourtDay {
  const CourtDay(this.slots, this.today, this.maxDaysAhead);

  final List<CourtSlot> slots;
  final DateTime today;
  final int maxDaysAhead;
}

/// Hourly court booking on the Hagzz server.
class VenuesApi {
  const VenuesApi();

  static String _day(DateTime date) =>
      DateFormat('yyyy-MM-dd', 'en').format(date);

  Future<CourtPage> courts(
      {int? sportId, String? search, DateTime? date, int page = 1}) async {
    final data = await _send(DioHelper.getData(
      url: 'venue-spaces',
      token: CachedVariables.token,
      query: {
        if (sportId != null) 'sport_id': sportId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (date != null) 'date': _day(date),
        'page': page,
      },
    ));
    return CourtPage(
      [
        for (final court in data['spaces'] as List)
          Court.fromJson(court as Map<String, dynamic>)
      ],
      data['page'] as int,
      data['totalPages'] as int,
    );
  }

  Future<Court> court(int id) async {
    final data = await _send(DioHelper.getData(
        url: 'venue-spaces/$id', token: CachedVariables.token));
    return Court.fromJson(data['space'] as Map<String, dynamic>);
  }

  Future<CourtDay> day(int courtId, DateTime date) async {
    final data = await _send(DioHelper.getData(
      url: 'venue-spaces/$courtId/slots',
      token: CachedVariables.token,
      query: {'date': _day(date)},
    ));
    return CourtDay(
      [
        for (final slot in data['slots'] as List)
          CourtSlot.fromJson(slot as Map<String, dynamic>)
      ],
      DateTime.parse(data['today'] as String),
      data['max_days_ahead'] as int,
    );
  }

  Future<CourtBooking> book(int courtId, SlotSelection selection) async {
    final data = await _send(DioHelper.postData(
      url: 'venue-bookings',
      token: CachedVariables.token,
      data: {
        'venue_space_id': courtId,
        'starts_at': DateFormat("yyyy-MM-dd'T'HH:mm:ss", 'en')
            .format(selection.startsAt),
        'duration_minutes': selection.minutes,
      },
    ));
    return CourtBooking.fromJson(data['booking'] as Map<String, dynamic>);
  }

  Future<({List<CourtBooking> upcoming, List<CourtBooking> past})>
      bookings() async {
    final data = await _send(
        DioHelper.getData(url: 'venue-bookings', token: CachedVariables.token));
    List<CourtBooking> read(String key) => [
          for (final booking in data[key] as List)
            CourtBooking.fromJson(booking as Map<String, dynamic>)
        ];
    return (upcoming: read('upcoming'), past: read('past'));
  }

  Future<void> cancel(int bookingId) => _send(DioHelper.postData(
      url: 'venue-bookings/$bookingId/cancel', token: CachedVariables.token));

  Future<Map<String, dynamic>> _send(Future<Response> request) async {
    final Response response;
    try {
      response = await request;
    } on DioException {
      throw const VenuesException();
    }
    final body = response.data;
    if (response.statusCode == 200 &&
        body is Map &&
        body['data'] is Map<String, dynamic>) {
      return body['data'] as Map<String, dynamic>;
    }
    final errors = body is Map ? body['errors'] : null;
    final reason = errors is Map ? errors['reason'] as String? : null;
    throw VenuesException(
      // Only refusals written for players carry a reason.
      message: reason != null ? body['message'] as String? : null,
      status: response.statusCode,
      reason: reason,
    );
  }
}

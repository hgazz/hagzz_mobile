import 'package:bookit/core/design/sport_visuals.dart';

enum SlotStatus { available, booked, past }

/// A bookable step of time. Times are the wall clock of the venue: the server
/// sends them without an offset and they are shown as they are.
class CourtSlot {
  const CourtSlot(
      {required this.startsAt, required this.endsAt, required this.status});

  factory CourtSlot.fromJson(Map<String, dynamic> json) => CourtSlot(
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        status:
            SlotStatus.values.asNameMap()[json['status']] ?? SlotStatus.booked,
      );

  final DateTime startsAt;
  final DateTime endsAt;
  final SlotStatus status;

  bool get isAvailable => status == SlotStatus.available;
}

/// A court, pitch or room rented by the hour.
class Court {
  const Court({
    required this.id,
    required this.name,
    required this.slotMinutes,
    required this.hourlyPrice,
    required this.currency,
    required this.venueName,
    this.description,
    this.capacity,
    this.opensAt,
    this.closesAt,
    this.sportId,
    this.sportName,
    this.address,
    this.phone,
    this.nextSlots = const [],
  });

  factory Court.fromJson(Map<String, dynamic> json) {
    final venue = json['venue'] as Map<String, dynamic>? ?? const {};
    final sport = json['sport'] as Map<String, dynamic>?;
    return Court(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      capacity: json['capacity'] as int?,
      slotMinutes: json['slot_minutes'] as int,
      hourlyPrice: json['hourly_price'] as num,
      currency: json['currency'] as String? ?? 'EGP',
      opensAt: json['opens_at'] as String?,
      closesAt: json['closes_at'] as String?,
      sportId: sport?['id'] as int?,
      sportName: sport?['name'] as String?,
      venueName: venue['name'] as String? ?? '',
      address: venue['address'] as String?,
      phone: venue['phone'] as String?,
      nextSlots: [
        for (final slot in json['next_slots'] as List? ?? const [])
          CourtSlot.fromJson(slot as Map<String, dynamic>),
      ],
    );
  }

  final int id;
  final String name;
  final String? description;
  final int? capacity;
  final int slotMinutes;
  final num hourlyPrice;
  final String currency;
  final String? opensAt;
  final String? closesAt;
  final int? sportId;
  final String? sportName;
  final String venueName;
  final String? address;
  final String? phone;
  final List<CourtSlot> nextSlots;

  SportVisual get visual =>
      SportVisual.of(id: sportId, name: '${sportName ?? ''} $name');

  /// Price shown before booking. The server works out the final one itself.
  num priceFor(int minutes) => hourlyPrice * minutes / 60;
}

class CourtBooking {
  const CourtBooking({
    required this.id,
    required this.reference,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.total,
    required this.remaining,
    required this.canCancel,
    required this.court,
  });

  factory CourtBooking.fromJson(Map<String, dynamic> json) => CourtBooking(
        id: json['id'] as int,
        reference: json['reference'] as String,
        status: json['status'] as String,
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        total: json['total_amount'] as num,
        remaining: json['remaining_amount'] as num? ?? 0,
        canCancel: json['can_cancel'] == true,
        court: Court.fromJson(json['space'] as Map<String, dynamic>),
      );

  final int id;
  final String reference;
  final String status;
  final DateTime startsAt;
  final DateTime endsAt;
  final num total;
  final num remaining;
  final bool canCancel;
  final Court court;
}

/// The run of neighbouring free slots a player has picked.
class SlotSelection {
  const SlotSelection(this.slots, this.start, this.count);

  /// Starts at slot [start] and takes an hour when that much time is free.
  factory SlotSelection.at(List<CourtSlot> slots, int start) {
    final minutes =
        slots[start].endsAt.difference(slots[start].startsAt).inMinutes;
    final free = freeRun(slots, start);
    final hour = (60 / minutes).ceil();
    return SlotSelection(slots, start, hour <= free ? hour : 1);
  }

  final List<CourtSlot> slots;
  final int start;
  final int count;

  /// How many slots are free one after the other from [start].
  static int freeRun(List<CourtSlot> slots, int start) {
    var end = start;
    while (end < slots.length && slots[end].isAvailable) {
      end++;
    }
    return end - start;
  }

  DateTime get startsAt => slots[start].startsAt;
  DateTime get endsAt => slots[start + count - 1].endsAt;
  int get minutes => endsAt.difference(startsAt).inMinutes;
  bool get canExtend => count < freeRun(slots, start);
  bool get canShorten => count > 1;
  bool contains(int index) => index >= start && index < start + count;

  SlotSelection extended() =>
      canExtend ? SlotSelection(slots, start, count + 1) : this;
  SlotSelection shortened() =>
      canShorten ? SlotSelection(slots, start, count - 1) : this;
}

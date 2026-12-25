import 'package:bookit/core/design/components.dart';

class TrainingModel {
  int? id;
  String? name;
  String? image;
  int? price;
  int? discount;
  String currency = 'EGP';
  String? startDate;
  String? endDate;
  int? maxPlayers;
  String? level;
  String? gender;
  String? ageGroup;
  int? active;
  int? classesCount;
  int? joinsCount;
  bool? isSaved;
  Academy? academy;
  String? address;
  String? sportIcon;
  int? sportId;
  String? sportName;
  String? startTime;
  String? endTime;

  /// Weekdays with a class; Monday is 1.
  Set<int> classDays = const {};

  /// Price to pay: [discount] is already the reduced price.
  num get finalPrice => (discount ?? 0) > 0 ? discount! : price ?? 0;

  TrainingModel(
      {this.id,
      this.name,
      this.image,
      this.price,
      this.startDate,
      this.endDate,
      this.maxPlayers,
      this.level,
      this.gender,
      this.ageGroup,
      this.active,
      this.classesCount,
      this.joinsCount,
      this.academy,
      this.isSaved,
      this.address,
      this.sportIcon});

  TrainingModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    price = (json['price'] as num?)?.round();
    currency = json['currency'] ?? 'EGP';
    discount = (json['discount_price'] as num?)?.round();
    startDate = json['start_date'];
    endDate = json['end_date'];
    isSaved = json['is_fav'];
    maxPlayers = json['max_players'];
    level = json['level'];
    gender = json['gender'];
    ageGroup = json['age_group'];
    active = json['active'];
    classesCount = json['classes_count'];
    joinsCount = json['joins_count'];
    sportId = json['sport_id'] ?? json['sport']?['id'];
    sportName = json['sport']?['name'];
    startTime = json['start_time'];
    endTime = json['end_time'];
    classDays = WeekStrip.parse(json['classes_days']);
    sportIcon = json['sport'] != null ? json['sport']["icon"] : null;
    academy =
        json['academy'] != null ? new Academy.fromJson(json['academy']) : null;
    address = json['address'] != null ? json['address']["address"] : null;
  }
}

class Academy {
  int? id;
  String? commercialName;
  String? logo;
  String? address;
  int? followsCount;

  Academy(
      {this.id,
      this.commercialName,
      this.logo,
      this.address,
      this.followsCount});

  Academy.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    commercialName = json['commercial_name'];
    logo = json['logo'];
    address = json['address'];
    followsCount = json["follows_count"];
  }
}

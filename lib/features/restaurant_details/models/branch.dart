class BranchLabel {
  const BranchLabel({
    required this.id,
    this.name,
    this.nameArabic,
    this.address,
    this.addressArabic,
    this.latitude,
    this.longitude,
  });
  final String? address, addressArabic;
  final double? latitude, longitude;
  final int id;
  final String? name;
  final String? nameArabic;

  factory BranchLabel.fromJson(Map json) => BranchLabel(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String?,
    nameArabic: json['nameArabic'] as String?,
    address: json['address'] as String?,
    addressArabic: json['addressArabic'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
  );

  static BranchLabel? fromSummary(Map json) => json['branchId'] is num
      ? BranchLabel(
          id: (json['branchId'] as num).toInt(),
          name: json['branchName'] as String?,
          nameArabic: json['branchNameArabic'] as String?,
        )
      : null;

  String label(String language) =>
      ((language == 'ar' ? nameArabic ?? name : name ?? nameArabic) ?? '')
          .trim();

  String title(String restaurant, String language) {
    final branch = label(language);
    return branch.isEmpty ? restaurant : '$restaurant · $branch';
  }
}

class RestaurantBranch extends BranchLabel {
  const RestaurantBranch({
    required super.id,
    super.name,
    super.nameArabic,
    this.phone,
    this.email,
    this.website,
    super.address,
    super.addressArabic,
    super.latitude,
    super.longitude,
    this.city,
    this.cityArabic,
    this.hours,
    this.timeZone,
  });
  final String? phone, email, website, city, cityArabic, timeZone;
  final List<OpeningInterval>? hours;

  factory RestaurantBranch.fromJson(Map json) => RestaurantBranch(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String?,
    nameArabic: json['nameArabic'] as String?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    website: json['website'] as String?,
    address: json['address'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    addressArabic: json['addressArabic'] as String?,
    city: json['cityEn'] as String?,
    cityArabic: json['cityAr'] as String?,
    timeZone: json['timeZone'] as String?,
    hours: (json['hours'] as List?)
        ?.map((e) => OpeningInterval.fromJson(e as Map))
        .toList(growable: false),
  );
}

class OpeningInterval {
  const OpeningInterval(this.day, this.opens, this.closes, this.nextDay);
  final int day, opens, closes;
  final bool nextDay;

  factory OpeningInterval.fromJson(Map json) => OpeningInterval(
    json['day'] as int,
    json['opens'] as int,
    json['closes'] as int,
    json['nextDay'] == true,
  );
}

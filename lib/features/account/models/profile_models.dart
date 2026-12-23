import 'package:thuraya/features/restaurant_details/models/branch.dart';

class ProfileSummaryDto {
  const ProfileSummaryDto({
    required this.userId,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.isEmailVerified,
    required this.reviewCount,
  });

  final int userId;
  final String name;
  final String? phoneNumber;
  final String? email;
  final bool isEmailVerified;
  final int reviewCount;

  factory ProfileSummaryDto.fromJson(Map<String, dynamic> json) {
    return ProfileSummaryDto(
      userId: _requiredInt(json, 'userId'),
      name: _requiredString(json, 'name'),
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      isEmailVerified: json['isEmailVerified'] == true,
      reviewCount: _requiredInt(json, 'reviewCount'),
    );
  }
}

class UserProfileDto {
  const UserProfileDto({
    required this.userId,
    required this.name,
    required this.phoneNumber,
    required this.isPhoneVerified,
    required this.email,
    required this.isEmailVerified,
    required this.createdAtUtc,
    required this.emailVerifiedAtUtc,
    required this.emailVerificationResendAvailableAtUtc,
    required this.pendingEmailChange,
    required this.pendingPhoneChange,
  });

  final int userId;
  final String name;
  final String? phoneNumber;
  final bool isPhoneVerified;
  final String? email;
  final bool isEmailVerified;
  final DateTime createdAtUtc;
  final DateTime? emailVerifiedAtUtc;
  final DateTime? emailVerificationResendAvailableAtUtc;
  final PendingContactChangeDto? pendingEmailChange;
  final PendingContactChangeDto? pendingPhoneChange;

  UserProfileDto withPendingContacts({
    required PendingContactChangeDto? emailChange,
    required PendingContactChangeDto? phoneChange,
  }) => UserProfileDto(
    userId: userId,
    name: name,
    phoneNumber: phoneNumber,
    isPhoneVerified: isPhoneVerified,
    email: email,
    isEmailVerified: isEmailVerified,
    createdAtUtc: createdAtUtc,
    emailVerifiedAtUtc: emailVerifiedAtUtc,
    emailVerificationResendAvailableAtUtc:
        emailVerificationResendAvailableAtUtc,
    pendingEmailChange: emailChange,
    pendingPhoneChange: phoneChange,
  );

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      userId: _requiredInt(json, 'userId'),
      name: _requiredString(json, 'name'),
      phoneNumber: json['phoneNumber'] as String?,
      isPhoneVerified: json['isPhoneVerified'] == true,
      email: json['email'] as String?,
      isEmailVerified: json['isEmailVerified'] == true,
      createdAtUtc: _requiredDate(json, 'createdAtUtc'),
      emailVerifiedAtUtc: _optionalDate(json['emailVerifiedAtUtc']),
      emailVerificationResendAvailableAtUtc: _optionalDate(
        json['emailVerificationResendAvailableAtUtc'],
      ),
      pendingEmailChange: PendingContactChangeDto.optionalFromJson(
        json['pendingEmailChange'],
      ),
      pendingPhoneChange: PendingContactChangeDto.optionalFromJson(
        json['pendingPhoneChange'],
      ),
    );
  }
}

class DeletionChallenge {
  const DeletionChallenge(this.challenge, this.verification);

  final String challenge;
  final PendingContactChangeDto verification;

  factory DeletionChallenge.fromJson(Map<String, dynamic> json) =>
      DeletionChallenge(
        _requiredString(json, 'challenge'),
        PendingContactChangeDto(
          value: _requiredString(json, 'phoneEnding'),
          expiresAtUtc: _requiredDate(json, 'expiresAtUtc'),
          resendAvailableAtUtc: _optionalDate(json['resendAvailableAtUtc']),
          attemptCount: 0,
        ),
      );
}

class PendingContactChangeDto {
  const PendingContactChangeDto({
    required this.value,
    required this.expiresAtUtc,
    required this.resendAvailableAtUtc,
    required this.attemptCount,
  });

  final String value;
  final DateTime expiresAtUtc;
  final DateTime? resendAvailableAtUtc;
  final int attemptCount;

  factory PendingContactChangeDto.fromJson(Map<String, dynamic> json) {
    return PendingContactChangeDto(
      value: _requiredString(json, 'value'),
      expiresAtUtc: _requiredDate(json, 'expiresAtUtc'),
      resendAvailableAtUtc: _optionalDate(json['resendAvailableAtUtc']),
      attemptCount: _requiredInt(json, 'attemptCount'),
    );
  }

  static PendingContactChangeDto? optionalFromJson(Object? value) {
    return value is Map
        ? PendingContactChangeDto.fromJson(Map<String, dynamic>.from(value))
        : null;
  }
}

class EmailVerificationDto {
  const EmailVerificationDto({
    required this.email,
    required this.isEmailVerified,
    required this.tokenExpiresAtUtc,
    required this.resendAvailableAtUtc,
    required this.emailVerifiedAtUtc,
  });

  final String email;
  final bool isEmailVerified;
  final DateTime? tokenExpiresAtUtc;
  final DateTime? resendAvailableAtUtc;
  final DateTime? emailVerifiedAtUtc;

  factory EmailVerificationDto.fromJson(Map<String, dynamic> json) {
    return EmailVerificationDto(
      email: _requiredString(json, 'email'),
      isEmailVerified: json['isEmailVerified'] == true,
      tokenExpiresAtUtc: _optionalDate(json['tokenExpiresAtUtc']),
      resendAvailableAtUtc: _optionalDate(json['resendAvailableAtUtc']),
      emailVerifiedAtUtc: _optionalDate(json['emailVerifiedAtUtc']),
    );
  }
}

class ProfileFavoriteRestaurantDto {
  const ProfileFavoriteRestaurantDto({
    this.available = true,
    this.branch,
    required this.restaurantId,
    this.branchCount = 1,
    required this.nameEn,
    required this.nameAr,
    required this.mainPhotoUrl,
    required this.userRatingAverage,
    required this.priceLevelId,
    required this.priceLevelName,
    required this.neighborhoodId,
    required this.neighborhoodNameAr,
    required this.neighborhoodNameEn,
    required this.hasThurayaStar,
  });

  final bool available;
  final BranchLabel? branch;
  final int restaurantId;
  final int branchCount;
  final String nameEn;
  final String? nameAr;
  final String? mainPhotoUrl;
  final double? userRatingAverage;
  final int priceLevelId;
  final String? priceLevelName;
  final int? neighborhoodId;
  final String? neighborhoodNameAr;
  final String? neighborhoodNameEn;
  final bool hasThurayaStar;

  factory ProfileFavoriteRestaurantDto.fromJson(Map<String, dynamic> json) {
    return ProfileFavoriteRestaurantDto(
      available: json["available"] != false,
      branch: BranchLabel.fromSummary(json),
      restaurantId: _requiredInt(json, 'restaurantId'),
      branchCount: json['branchCount'] as int? ?? 1,
      nameEn: _requiredString(json, 'nameEn'),
      nameAr: json['nameAr'] as String?,
      mainPhotoUrl: json['mainPhotoUrl'] as String?,
      userRatingAverage: (json['userRatingAverage'] as num?)?.toDouble(),
      priceLevelId: _requiredInt(json, 'priceLevelId'),
      priceLevelName: json['priceLevelName'] as String?,
      neighborhoodId: (json['neighborhoodId'] as num?)?.toInt(),
      neighborhoodNameAr: json['neighborhoodNameAr'] as String?,
      neighborhoodNameEn: json['neighborhoodNameEn'] as String?,
      hasThurayaStar: json['hasThurayaStar'] == true,
    );
  }

  String get arabicName => _valueOrFallback(nameAr, nameEn);

  String get arabicNeighborhood =>
      _valueOrFallback(neighborhoodNameAr, neighborhoodNameEn ?? '');

  String localizedName(String language) =>
      language == 'ar' ? arabicName : _valueOrFallback(nameEn, nameAr ?? '');

  String localizedNeighborhood(String language) => language == 'ar'
      ? arabicNeighborhood
      : _valueOrFallback(neighborhoodNameEn, neighborhoodNameAr ?? '');
}

class ProfileReviewDto {
  const ProfileReviewDto({
    required this.reviewId,
    this.available = true,
    this.branch,
    required this.restaurantId,
    required this.restaurantNameEn,
    required this.restaurantNameAr,
    required this.restaurantMainPhotoUrl,
    required this.rating,
    required this.comment,
    required this.createdAtUtc,
    required this.updatedAtUtc,
  });

  final int reviewId;
  final bool available;
  final BranchLabel? branch;
  final int restaurantId;
  final String restaurantNameEn;
  final String? restaurantNameAr;
  final String? restaurantMainPhotoUrl;
  final int rating;
  final String? comment;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;

  factory ProfileReviewDto.fromJson(Map<String, dynamic> json) {
    return ProfileReviewDto(
      reviewId: _requiredInt(json, 'reviewId'),
      available: json["available"] != false,
      branch: BranchLabel.fromSummary(json),
      restaurantId: _requiredInt(json, 'restaurantId'),
      restaurantNameEn: _requiredString(json, 'restaurantNameEn'),
      restaurantNameAr: json['restaurantNameAr'] as String?,
      restaurantMainPhotoUrl: json['restaurantMainPhotoUrl'] as String?,
      rating: _requiredInt(json, 'rating'),
      comment: json['comment'] as String?,
      createdAtUtc: _requiredDate(json, 'createdAtUtc'),
      updatedAtUtc: _optionalDate(json['updatedAtUtc']),
    );
  }

  String get arabicRestaurantName =>
      _valueOrFallback(restaurantNameAr, restaurantNameEn);

  String localizedRestaurantName(String language) => language == 'ar'
      ? arabicRestaurantName
      : _valueOrFallback(restaurantNameEn, restaurantNameAr ?? '');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  return _requiredNumber(json, key).toInt();
}

num _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value;
  throw FormatException('Missing or invalid "$key" in profile data.');
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Missing or invalid "$key" in profile data.');
}

DateTime _requiredDate(Map<String, dynamic> json, String key) {
  final value = _optionalDate(json[key]);
  if (value != null) return value;
  throw FormatException('Missing or invalid "$key" in profile data.');
}

DateTime? _optionalDate(Object? value) {
  return value is String ? DateTime.tryParse(value)?.toUtc() : null;
}

String _valueOrFallback(String? value, String fallback) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? fallback.trim() : trimmed;
}

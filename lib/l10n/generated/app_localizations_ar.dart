// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get discoveryClearQuery => 'مسح البحث';

  @override
  String get discoveryRecent => 'عمليات البحث الأخيرة';

  @override
  String get discoveryRemoveRecent => 'إزالة عملية البحث';

  @override
  String get discoveryExplore => 'اكتشف أماكن جديدة';

  @override
  String get discoveryHighlyRated => 'الأعلى تقييمًا';

  @override
  String get discoveryBrowseArea => 'استكشف هذه المنطقة';

  @override
  String get discoveryCuisines => 'استكشف حسب المطبخ';

  @override
  String get discoveryCurrentArea => 'المنطقة المحددة على الخريطة';

  @override
  String discoveryCityScope(String city) {
    return 'في أنحاء $city';
  }

  @override
  String discoveryCityAction(String city) {
    return 'ابحث في كل $city';
  }

  @override
  String get discoverySearchArea => 'ابحث في هذه المنطقة';

  @override
  String get discoveryMorePins => 'عرض المزيد على الخريطة';

  @override
  String get discoveryLoadMore => 'عرض المزيد من النتائج';

  @override
  String get discoveryMoreError => 'تعذّر تحميل المزيد من النتائج.';

  @override
  String get discoveryError => 'تعذّر تحميل نتائج البحث. حاول مرة أخرى.';

  @override
  String get discoveryNoResults => 'لا توجد مطاعم تطابق بحثك.';

  @override
  String get discoveryNoFilteredResults => 'لا توجد مطاعم تطابق عوامل التصفية.';

  @override
  String get discoveryResetFilters => 'مسح عوامل التصفية';

  @override
  String get discoveryBroadenArea => 'ابحث في المدينة كلها';

  @override
  String get discoveryLoading => 'جارٍ البحث عن المطاعم';

  @override
  String discoveryLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحميل $count نتيجة',
      few: 'تم تحميل $count نتائج',
      two: 'تم تحميل نتيجتين',
      one: 'تم تحميل نتيجة واحدة',
      zero: 'لم تُحمّل نتائج بعد',
    );
    return '$_temp0';
  }

  @override
  String get appTitle => 'ثريا';

  @override
  String get back => 'رجوع';

  @override
  String get trendingTitle => 'الترند';

  @override
  String get trendingDescription => 'المطاعم الأكثر رواجاً';

  @override
  String get trendingEmpty => 'لا توجد مطاعم في الترند حالياً';

  @override
  String get trendingLoadError => 'تعذر تحميل مطاعم الترند حالياً';

  @override
  String trendingRankLabel(int rank) {
    return 'المرتبة $rank';
  }

  @override
  String get activeNow => 'نشط الآن';

  @override
  String get trendingRestaurantOneName => 'إيليا للغوص';

  @override
  String get trendingRestaurantOneDetails => 'مأكولات بحرية • العليا';

  @override
  String get trendingRestaurantTwoName => 'محمصة الأصول';

  @override
  String get trendingRestaurantTwoDetails => 'مقهى مختص • الملقا';

  @override
  String get trendingRestaurantThreeName => 'لوكوموتيف';

  @override
  String get trendingRestaurantThreeDetails => 'حلويات فاخرة • السليمانية';

  @override
  String get restaurantOneCategory => 'مأكولات بحرية';

  @override
  String get restaurantOneNeighborhood => 'العليا';

  @override
  String get restaurantOneDescription =>
      'يقدم إيليا للغوص تجربة مأكولات بحرية استثنائية تمزج بين النكهات العالمية العصرية واللمسات البحرية الكلاسيكية. يتميز بأجواء فاخرة وخدمة راقية تلبي تطلعات الذواقة الباحثين عن التفرد.';

  @override
  String get restaurantTwoCategory => 'مقهى مختص';

  @override
  String get restaurantTwoNeighborhood => 'الملقا';

  @override
  String get restaurantTwoDescription =>
      'تقدم محمصة الأصول تجربة قهوة مختصة تهتم بأدق التفاصيل، من اختيار المحاصيل وتحميصها إلى تقديمها في أجواء هادئة وعصرية تناسب عشاق القهوة.';

  @override
  String get restaurantThreeCategory => 'حلويات فاخرة';

  @override
  String get restaurantThreeNeighborhood => 'السليمانية';

  @override
  String get restaurantThreeDescription =>
      'يقدم لوكوموتيف تشكيلة مبتكرة من الحلويات الفاخرة المحضرة بعناية، مع نكهات متوازنة وتقديم أنيق في أجواء دافئة تناسب اللقاءات المميزة.';

  @override
  String get saveRestaurant => 'حفظ المطعم';

  @override
  String get thurayaStar => 'نجمة ثريا';

  @override
  String get thurayaStarDescription => 'حائز على نجمة التميز للإبداع الطهوي';

  @override
  String get thurayaRatingLabel => 'تقييم ثريا';

  @override
  String userReviewCount(int count) {
    return '$count تقييم مستخدم';
  }

  @override
  String get call => 'اتصال';

  @override
  String get directions => 'الاتجاهات';

  @override
  String get share => 'مشاركة';

  @override
  String get directionsUnavailable => 'تعذر فتح الاتجاهات حالياً.';

  @override
  String get shareUnavailable => 'تعذرت مشاركة المطعم حالياً.';

  @override
  String get aboutRestaurant => 'نبذة عن المطعم';

  @override
  String get photos => 'الصور';

  @override
  String get overviewTab => 'نظرة عامة';

  @override
  String get detailsThurayaTab => 'مراجعة ثريا';

  @override
  String get detailsMenuTab => 'المنيو';

  @override
  String get detailsViewAllPhotos => 'عرض جميع الصور';

  @override
  String get detailsWhatWeTried => 'وش جربنا؟';

  @override
  String get detailsThurayaRating => 'تقييم ثريا';

  @override
  String get detailsThurayaAverage => 'المعدل العام';

  @override
  String get detailsTaste => 'الطعم';

  @override
  String get detailsQualityForPrice => 'جودة الأكل مقابل السعر';

  @override
  String get detailsAtmosphere => 'أجواء المكان';

  @override
  String get detailsService => 'الخدمة';

  @override
  String get detailsOpenMenu => 'فتح المنيو الإلكتروني';

  @override
  String get detailsNoMenu => 'المنيو غير متوفر لهذا المطعم حاليًا.';

  @override
  String get detailsMenuUnavailable => 'تعذّر فتح رابط المنيو.';

  @override
  String get reviewAddPhotos => 'أضف صورًا (اختياري)';

  @override
  String get reviewRemovePhoto => 'إزالة الصورة';

  @override
  String get reviewPhotoPickerError => 'تعذّر فتح الصور. حاول مرة أخرى.';

  @override
  String get reviewPhotoSizeError =>
      'اختر حتى ثلاث صور، بحد أقصى ٥ ميغابايت لكل صورة.';

  @override
  String get detailsNoThurayaEvaluation => 'لم تقيّم ثريا هذا المطعم بعد.';

  @override
  String get detailsNoThurayaHint =>
      'بعد تقييمه، ستجد هنا الأطباق التي جربناها وتقييمنا لها.';

  @override
  String get detailsAwardExplanation => 'وسام تمنحه ثريا لمطاعم مختارة.';

  @override
  String get detailsOptionalComment => 'تعليقك (اختياري)';

  @override
  String get detailsPreviousPhoto => 'الصورة السابقة';

  @override
  String get detailsNextPhoto => 'الصورة التالية';

  @override
  String get detailsRestaurantPhotos => 'صور المطعم';

  @override
  String get detailsGuestPhotos => 'صور الزوار';

  @override
  String get detailsGuestPhoto => 'صورة من زائر';

  @override
  String get detailsWriteReviewAction => 'اكتب مراجعتك';

  @override
  String detailsRatingValue(String rating) {
    return '$rating من ٥';
  }

  @override
  String get detailsEmptyOverview => 'ستظهر المزيد من التفاصيل هنا عند توفرها.';

  @override
  String get detailsRatingBreakdown => 'توزيع التقييمات';

  @override
  String detailsReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا تقييمات',
    );
    return '$_temp0';
  }

  @override
  String detailsRatingBreakdownValue(int rating, int count) {
    return 'التقييم $rating من ٥، عدد التقييمات $count';
  }

  @override
  String get communityRating => 'تقييم المجتمع';

  @override
  String get restaurantHighlights => 'أبرز المعلومات';

  @override
  String get restaurantInformation => 'معلومات المطعم';

  @override
  String get restaurantLocation => 'الموقع';

  @override
  String get cuisines => 'المطابخ';

  @override
  String get price => 'السعر';

  @override
  String get outOfFive => 'من 5';

  @override
  String get readMore => 'عرض المزيد';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get noPhotosAvailable => 'لا توجد صور للمطعم بعد';

  @override
  String get noPhotosAvailableSubtitle => 'ستظهر الصور هنا عند توفرها.';

  @override
  String get thurayaStarMeaning => 'ما هي نجمة ثريا؟';

  @override
  String get thurayaStarMeaningDescription =>
      'نجمة ثريا هي وسام حصري تمنحه ثريا. وهي مستقلة عن تقييم ثريا الرقمي وتقييمات المجتمع.';

  @override
  String photoPosition(int current, int total) {
    return 'الصورة $current من $total';
  }

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get openRestaurantReviews => 'عرض تقييمات المستخدمين';

  @override
  String ratingCount(int count) {
    return '$count تقييم';
  }

  @override
  String get noReviewsYet => 'لا توجد تقييمات حتى الآن';

  @override
  String get loadingReviews => 'جارٍ تحميل التقييمات...';

  @override
  String get reviewsLoadError => 'تعذر تحميل التقييمات.';

  @override
  String get homeSearchHint => 'ابحث عن مطعم أو مقهى';

  @override
  String get homeAwardOnly => 'الحاصلون على نجمة ثريا فقط';

  @override
  String get homeAwardHint => 'تكريم تمنحه ثريا';

  @override
  String homeShowResultsCount(int count) {
    return 'عرض النتائج ($count)';
  }

  @override
  String get homeCategoryChinese => 'صيني';

  @override
  String get homeCategoryAsian => 'آسيوي';

  @override
  String get homeCategorySaudi => 'سعودي';

  @override
  String get homeCategoryGulf => 'خليجي';

  @override
  String get homeCategoryAmerican => 'أمريكي';

  @override
  String get homeCategoryItalian => 'إيطالي';

  @override
  String get homeCategoryIndian => 'هندي';

  @override
  String get homeCategoryJapanese => 'ياباني';

  @override
  String get homeCategoryCafe => 'مقهى';

  @override
  String get homeCategoryOther => 'أخرى';

  @override
  String get homePriceBudget => 'اقتصادي';

  @override
  String get homePriceModerate => 'متوسط';

  @override
  String get homePriceUpscale => 'مرتفع';

  @override
  String get homePricePremium => 'فاخر';

  @override
  String get homeViewDetails => 'عرض التفاصيل';

  @override
  String get homeRestaurantType => 'مطعم';

  @override
  String homeMinimumRatingOption(int rating) {
    return '$rating من ٥ على الأقل';
  }

  @override
  String get searchRestaurant => 'ابحث عن مطعم...';

  @override
  String get closeSearch => 'إغلاق البحث';

  @override
  String get filterRestaurants => 'تصفية المطاعم';

  @override
  String get searchFiltersTitle => 'الفلاتر';

  @override
  String get homeFilterReset => 'إعادة ضبط';

  @override
  String get priceFilter => 'نطاق السعر';

  @override
  String get categoryFilter => 'المطابخ والتصنيفات';

  @override
  String get ratingFilter => 'الحد الأدنى لتقييم المستخدمين';

  @override
  String get minimumRatingHint => 'الحد الأدنى للتقييم';

  @override
  String get hasThurayaRatingFilter => 'تقييمات ثريا';

  @override
  String get showResults => 'عرض النتائج';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get mapView => 'الخريطة';

  @override
  String get listView => 'القائمة';

  @override
  String restaurantResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مطعمًا',
      few: '$count مطاعم',
      two: 'مطعمان',
      one: 'مطعم واحد',
      zero: 'لا مطاعم',
    );
    return '$_temp0';
  }

  @override
  String get noSearchResultsTitle => 'ما لقينا مطاعم تطابق بحثك';

  @override
  String get noSearchResultsSubtitle => 'جرّب تغيير البحث أو إزالة بعض الفلاتر';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get searchResultsError => 'تعذر تحميل نتائج البحث';

  @override
  String get filterOptionsError => 'تعذر تحميل خيارات الفلاتر';

  @override
  String get activeFilters => 'الفلاتر النشطة';

  @override
  String get currentLocation => 'موقعي الحالي';

  @override
  String get locatingCurrentLocation => 'جارٍ تحديد موقعك الحالي';

  @override
  String get locationPermissionDenied => 'تم رفض إذن الوصول إلى الموقع';

  @override
  String get locationPermissionPermanentlyDenied =>
      'تم حظر الوصول إلى الموقع. يمكنك تفعيله من الإعدادات.';

  @override
  String get locationServicesDisabled => 'خدمات الموقع غير مفعلة';

  @override
  String get locationUnavailable => 'تعذر تحديد موقعك حالياً. حاول مرة أخرى.';

  @override
  String get restaurantMarkersUnavailable =>
      'تعذر تحميل المطاعم على الخريطة حالياً';

  @override
  String get loadingRestaurantDetails => 'جارٍ تحميل بيانات المطعم...';

  @override
  String get restaurantDetailsUnavailable => 'تعذر تحميل بيانات المطعم حالياً';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String serviceAvailableInRegion(String region) {
    return 'الخدمة متاحة حالياً داخل $region فقط';
  }

  @override
  String get settings => 'الإعدادات';

  @override
  String get homeRestaurantName => 'نوزومي';

  @override
  String get homeRestaurantCategory => 'مأكولات يابانية عصرية';

  @override
  String get homeRestaurantNeighborhood => 'العليا';

  @override
  String get homeRestaurantDescription =>
      'يقدم نوزومي تجربة يابانية عصرية راقية تجمع بين الأطباق الأنيقة والنكهات المتوازنة والخدمة المميزة في أجواء فاخرة.';

  @override
  String minutesAway(int count) {
    return '$count د';
  }

  @override
  String get search => 'البحث';

  @override
  String get trending => 'الترند';

  @override
  String get wheel => 'العجلة';

  @override
  String get wheelHeroTitle => 'محتار؟ خلها علينا';

  @override
  String get wheelHeroSubtitle => 'لف العجلة وجرب حظك';

  @override
  String get addWheelOption => 'أضف خياراً';

  @override
  String get enterWheelOption => 'أدخل اسم خيار';

  @override
  String get duplicateWheelOption => 'هذا الخيار موجود بالفعل';

  @override
  String get minimumWheelOptions => 'أضف خيارين على الأقل';

  @override
  String get spinWheel => 'لف العجلة';

  @override
  String get yourWheelChoice => 'اختيارك هو';

  @override
  String get wheelSpinAgain => 'لف مرة أخرى';

  @override
  String get wheelDismissResult => 'تم';

  @override
  String get wheelEmptyState => 'أضف خياراتك وابدأ اللف';

  @override
  String get removeWheelOption => 'إزالة الخيار';

  @override
  String get wheelNetworkError => 'تعذر الاتصال بالعجلة حالياً. حاول مرة أخرى.';

  @override
  String get wheelBadRequestError =>
      'تعذر إكمال طلب العجلة. تحقق من الخيارات وحاول مرة أخرى.';

  @override
  String get wheelForbiddenError =>
      'ليس لديك صلاحية للوصول إلى جلسة العجلة هذه.';

  @override
  String get wheelNotFoundError =>
      'جلسة العجلة هذه لم تعد متاحة. حاول مرة أخرى.';

  @override
  String get wheelInvalidResponseError =>
      'أعادت العجلة نتيجة غير متوقعة. حاول مرة أخرى.';

  @override
  String get chooseRestaurant => 'اختر لي مطعم';

  @override
  String get chooseRestaurantNavigation => 'اختر لي';

  @override
  String get account => 'حسابي';

  @override
  String get home => 'الرئيسية';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get authenticationWelcome => 'مرحباً بك في ثريا';

  @override
  String get loginSubtitle =>
      'أدخل رقم جوالك للمتابعة إلى مزايا ثريا التي تتطلب حساباً.';

  @override
  String get phoneNumber => 'رقم الجوال';

  @override
  String get phoneNumberHint => '05XXXXXXXX';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get otpTitle => 'توثيق رقم الجوال';

  @override
  String get otpSubtitle => 'أدخل رمز التحقق المرسل إلى رقم جوالك.';

  @override
  String otpSentTo(String phoneNumber) {
    return 'أرسلنا رمز تحقق إلى $phoneNumber';
  }

  @override
  String get otpCode => 'رمز التحقق';

  @override
  String get otpHint => 'أدخل الرمز';

  @override
  String get verifyOtp => 'تحقق من الرمز';

  @override
  String get resendOtp => 'إعادة إرسال الرمز';

  @override
  String get otpSent => 'تم إرسال رمز تحقق جديد.';

  @override
  String get invalidOtp => 'أدخل رمز تحقق صحيحاً';

  @override
  String get otpTooManyRequests =>
      'محاولات كثيرة. انتظر قليلاً ثم حاول مرة أخرى.';

  @override
  String otpRetryIn(String time) {
    return 'حاول مرة أخرى بعد $time';
  }

  @override
  String get otpUseExisting => 'لديّ رمز تحقق بالفعل';

  @override
  String otpResendAfter(String time) {
    return 'إعادة إرسال الرمز بعد $time';
  }

  @override
  String get otpUnavailable =>
      'خدمة توثيق الجوال غير متاحة حالياً. حاول مرة أخرى.';

  @override
  String get registrationTitle => 'إكمال التسجيل';

  @override
  String get registrationSubtitle =>
      'هذا الرقم غير مسجل. أكمل بياناتك لإنشاء حساب ثريا.';

  @override
  String get fullName => 'الاسم';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get createAccount => 'إنشاء الحساب';

  @override
  String get registrationAgreement => 'أوافق على ما يلي';

  @override
  String get registrationAgreementLabel =>
      'أوافق على سياسة الخصوصية والشروط والأحكام';

  @override
  String get registrationAgreementRequired =>
      'يرجى تحديد خانة الموافقة للمتابعة.';

  @override
  String get changePhoneNumber => 'تغيير رقم الجوال';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidSaudiPhone =>
      'أدخل رقم جوال سعودي صحيحاً من 10 أرقام يبدأ بـ 05';

  @override
  String get invalidNameCharacters =>
      'يقبل الاسم الحروف العربية أو الإنجليزية والمسافات فقط';

  @override
  String get invalidEmailCharacters =>
      'البريد الإلكتروني يحتوي على أحرف غير صالحة';

  @override
  String get emailAlreadyInUse => 'البريد الإلكتروني مستخدم بالفعل';

  @override
  String maximumLengthExceeded(int maxLength) {
    return 'الحد الأقصى $maxLength حرفاً';
  }

  @override
  String get invalidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get authenticationUnavailable =>
      'تعذر إكمال تسجيل الدخول حالياً. حاول مرة أخرى.';

  @override
  String get accountGuestTitle => 'مرحباً بك في ثريا';

  @override
  String get accountGuestSubtitle =>
      'سجّل الدخول لاستخدام المفضلة والمزايا الخاصة بحسابك.';

  @override
  String accountWelcome(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get accountAuthenticatedSubtitle =>
      'جلستك محفوظة بأمان ويمكنك استخدام مزايا ثريا المحمية.';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get loggingOut => 'جارٍ تسجيل الخروج...';

  @override
  String get addToFavorites => 'إضافة إلى المفضلة';

  @override
  String get removeFromFavorites => 'إزالة من المفضلة';

  @override
  String get favoriteUpdateUnavailable =>
      'تعذر تحديث المفضلة حالياً. حاول مرة أخرى.';

  @override
  String get manageAccount => 'إدارة الحساب';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deletionWarning =>
      'سيُحذف ملفك الشخصي وتقييماتك وتعليقاتك وصورك ومفضلاتك وسجل العجلة نهائيًا، وسيتم تسجيل خروجك من جميع الأجهزة. لا يمكنك التراجع عن الحذف.';

  @override
  String get sendDeletionCode => 'إرسال رمز التحقق';

  @override
  String get confirmDeletion => 'تأكيد حذف الحساب';

  @override
  String get deletionCodeHint =>
      'أدخل رمز التحقق المرسل إلى رقم جوالك المنتهي بـ';

  @override
  String get deletePermanently => 'حذف الحساب نهائيًا';

  @override
  String get accountDeleted => 'تم حذف حسابك بنجاح.';

  @override
  String get deletionFailed =>
      'تعذّر تأكيد الحذف. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get deletionSupport =>
      'للمساعدة في حذف حسابك، راسلنا على thuraya.rd@gmail.com. لا تشارك رمز التحقق مع أحد.';

  @override
  String get profileDetailsTitle => 'بياناتي';

  @override
  String get myFavorites => 'مفضلاتي';

  @override
  String get myReviews => 'مراجعاتي';

  @override
  String get emailVerified => 'موثق';

  @override
  String get emailUnverified => 'غير موثق';

  @override
  String get verifyEmail => 'توثيق البريد الإلكتروني';

  @override
  String get resendVerificationEmail => 'إعادة إرسال رسالة التوثيق';

  @override
  String resendVerificationEmailIn(int seconds) {
    return 'إعادة الإرسال خلال $secondsث';
  }

  @override
  String get sendingVerificationEmail => 'جارٍ إرسال رسالة التوثيق...';

  @override
  String get verificationEmailSent =>
      'تم إرسال رسالة التوثيق. افتح الرابط في البريد ثم ارجع إلى ثريا.';

  @override
  String get verificationEmailRateLimited =>
      'انتظر قليلاً قبل طلب رسالة توثيق أخرى.';

  @override
  String get verificationEmailRequestFailed =>
      'تعذر إرسال رسالة التوثيق. حاول مرة أخرى.';

  @override
  String reviewsWritten(int count) {
    return '$count مراجعة';
  }

  @override
  String get profileDetailsSubtitle => 'معلومات حسابك في ثريا';

  @override
  String get favoritesSubtitle => 'المطاعم اللي حفظتها للرجوع لها بسهولة';

  @override
  String get myReviewsSubtitle => 'آراؤك وتجاربك مع المطاعم';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get phoneLabel => 'رقم الجوال';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailVerificationLabel => 'حالة توثيق البريد';

  @override
  String get notAdded => 'غير مضاف';

  @override
  String memberSince(int year) {
    return 'عضو منذ $year';
  }

  @override
  String get profileLoadError => 'تعذر تحميل البيانات';

  @override
  String get favoritesEmptyTitle => 'ما عندك مطاعم مفضلة للحين';

  @override
  String get favoritesEmptySubtitle => 'أضف المطاعم اللي تعجبك وبتلقاها هنا';

  @override
  String get reviewsEmptyTitle => 'ما كتبت أي مراجعة للحين';

  @override
  String get reviewsEmptySubtitle => 'جرّب مطعم وشاركنا رأيك';

  @override
  String get exploreRestaurants => 'استكشف المطاعم';

  @override
  String get removeFavorite => 'إزالة من المفضلة';

  @override
  String get favoriteRemoveError => 'تعذر إزالة المطعم من المفضلة حالياً';

  @override
  String get refresh => 'تحديث';

  @override
  String get chooseStepOf => 'من';

  @override
  String get choosePriceTitle => 'وش ميزانيتك؟';

  @override
  String get choosePriceSubtitle => 'حدد مستوى السعر المناسب لك';

  @override
  String get chooseCategoryTitle => 'وش تشتهي اليوم؟';

  @override
  String get chooseCategorySubtitle => 'اختر نوعاً أو أكثر، أو اختر الكل';

  @override
  String get allCuisines => 'الكل';

  @override
  String get chooseNeighborhoodTitle => 'وين ودك تاكل؟';

  @override
  String get chooseNeighborhoodSubtitle => 'اختر الحي أو الأحياء المناسبة لك';

  @override
  String get next => 'التالي';

  @override
  String get selectionRequired => 'اختر خياراً واحداً على الأقل للمتابعة';

  @override
  String get searchNeighborhood => 'ابحث عن حي...';

  @override
  String get selectedNeighborhoods => 'الأحياء المختارة';

  @override
  String get allNeighborhoods => 'كل الأحياء';

  @override
  String get allNeighborhoodsHint =>
      'خلّ الاختيار مفتوحاً ونبحث لك في كل الأحياء';

  @override
  String get noNeighborhoodResults => 'ما لقينا حياً بهذا الاسم';

  @override
  String get chooseLoading => 'لحظة... ثريا تختار لك';

  @override
  String get recommendationTitle => 'اختيار ثريا لك';

  @override
  String get viewRestaurant => 'عرض المطعم';

  @override
  String get chooseAnother => 'اختيار مطعم آخر';

  @override
  String get changeSelections => 'تغيير الاختيارات';

  @override
  String get noMatchTitle => 'ما لقينا مطعم يطابق كل اختياراتك';

  @override
  String get noMatchSubtitle => 'جرب توسع اختياراتك ونختار لك من جديد';

  @override
  String get editSelections => 'تعديل الاختيارات';

  @override
  String get chooseLookupError => 'تعذر تحميل خيارات المطاعم حالياً';

  @override
  String get chooseRequestError => 'تعذر اختيار مطعم حالياً. حاول مرة أخرى.';

  @override
  String get recommendedRestaurant => 'مطعم مقترح لك';

  @override
  String get writeYourReview => 'اكتب مراجعتك';

  @override
  String get yourRating => 'تقييمك';

  @override
  String get reviewRatingBad => 'سيئ';

  @override
  String get reviewRatingAcceptable => 'مقبول';

  @override
  String get reviewRatingGood => 'جيد';

  @override
  String get reviewRatingVeryGood => 'جيد جداً';

  @override
  String get reviewRatingExcellent => 'ممتاز';

  @override
  String get reviewCommentLabel => 'تعليقك';

  @override
  String get reviewCommentHint => 'اكتب تجربتك مع المطعم...';

  @override
  String get submitReview => 'إرسال المراجعة';

  @override
  String get modAi =>
      'أوافق على إرسال هذا التعليق والصور المرفقة إلى OpenAI لفحص المحتوى المسيء.';

  @override
  String get modManual =>
      'اختياري. إن لم توافق، تراجع الإدارة تعليقك. تخضع الصور دائمًا للموافقة قبل النشر.';

  @override
  String get modHeld => 'مراجعتك بانتظار موافقة الإدارة.';

  @override
  String get modPhotosHeld => 'نُشر تقييمك. الصور بانتظار موافقة الإدارة.';

  @override
  String get modMenu => 'الإبلاغ أو الحظر';

  @override
  String get modReview => 'الإبلاغ عن التقييم';

  @override
  String get modPhoto => 'الإبلاغ عن الصورة';

  @override
  String get modAuthor => 'الإبلاغ عن المستخدم';

  @override
  String get modBlock => 'حظر المستخدم';

  @override
  String get modBlockHelp =>
      'هل تريد إخفاء تقييمات هذا المستخدم وصوره عن حسابك؟ يمكنك إلغاء الحظر من إدارة الحساب.';

  @override
  String get modBlocked => 'المستخدمون المحظورون';

  @override
  String get modEmptyBlocks => 'لم تحظر أي مستخدم.';

  @override
  String get modUnblock => 'إلغاء الحظر';

  @override
  String get modReason => 'ما سبب البلاغ؟';

  @override
  String get modIndecency => 'محتوى خادش للحياء';

  @override
  String get modThreat => 'تهديد أو تحرش';

  @override
  String get modPrivacy => 'انتهاك الخصوصية';

  @override
  String get modFake => 'تقييم مزيف';

  @override
  String get modSpam => 'إعلان أو محتوى مزعج';

  @override
  String get modIrrelevant => 'محتوى غير متعلق بالمكان';

  @override
  String get modOther => 'سبب آخر';

  @override
  String get modThanks => 'وصلنا بلاغك وستراجعه الإدارة.';

  @override
  String get modHidden => 'أُخفي المحتوى لحين مراجعته.';

  @override
  String get modBlockedDone => 'تم حظر المستخدم.';

  @override
  String get modAlready => 'سبق أن أبلغت عن هذا المحتوى.';

  @override
  String get modOwn => 'لا يمكنك الإبلاغ عن نفسك أو حظر حسابك.';

  @override
  String get modFailed => 'تعذّر إتمام الطلب. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get modBanned =>
      'تم حظر حسابك. للمساعدة أو الاعتراض، راسلنا على thuraya.rd@gmail.com.';

  @override
  String get modQueue => 'مراجعة المحتوى';

  @override
  String get modEmpty => 'لا يوجد محتوى بانتظار المراجعة.';

  @override
  String get modBan => 'حظر الحساب';

  @override
  String get modBanHelp =>
      'سيتم إنهاء جميع الجلسات ومنع المستخدم من تسجيل الدخول.';

  @override
  String get modBannedUsers => 'الحسابات المحظورة';

  @override
  String get modRestoreUser => 'رفع الحظر';

  @override
  String get modApprove => 'موافقة';

  @override
  String get modDismiss => 'رفض البلاغات';

  @override
  String get modRemove => 'إزالة نهائية';

  @override
  String get modRemoveHelp =>
      'لا يمكن التراجع عن الإزالة. عند إزالة التقييم تُحذف صوره أيضًا.';

  @override
  String get modPending => 'بانتظار الموافقة';

  @override
  String get modAiFlag => 'رصد OpenAI محتوى قد يكون مسيئًا';

  @override
  String get modKeyword => 'تطابق مع كلمة محظورة';

  @override
  String get modUnavailable => 'تعذّر الفحص الآلي';

  @override
  String get modReported => 'أُخفي بعد بلاغ';

  @override
  String get modPreview => 'عرض الصورة';

  @override
  String get modApproved => 'معتمد';

  @override
  String get modPhotoLabel => 'صورة التقييم';

  @override
  String get modReportOnAuthor => 'بلاغ عن مستخدم';

  @override
  String get modUserAction => 'إجراء على الحساب';

  @override
  String get reviewCreatedSuccess => 'تمت إضافة مراجعتك بنجاح';

  @override
  String get reviewSubmitError => 'تعذر إرسال المراجعة حالياً. حاول مرة أخرى.';

  @override
  String get reviewDuplicateError =>
      'سبق أن قيّمت هذا الفرع. يمكنك تعديل تقييمك من حسابك.';

  @override
  String get editProfileField => 'تعديل';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get cancel => 'إلغاء';

  @override
  String get verified => 'موثق';

  @override
  String get unverified => 'غير موثق';

  @override
  String get editNameTitle => 'تعديل الاسم';

  @override
  String get editEmailTitle => 'تغيير البريد الإلكتروني';

  @override
  String get editPhoneTitle => 'تغيير رقم الجوال';

  @override
  String get nameRequired => 'أدخل اسمك';

  @override
  String get profileUpdateSuccess => 'تم تحديث بياناتك.';

  @override
  String get profileUpdateFailed => 'تعذر تحديث بياناتك. حاول مرة أخرى.';

  @override
  String get pendingEmailTitle => 'تغيير البريد بانتظار التوثيق';

  @override
  String pendingEmailMessage(String email) {
    return 'أرسلنا رابط توثيق إلى $email. سيبقى بريدك الحالي فعالاً حتى تؤكد البريد الجديد.';
  }

  @override
  String get pendingPhoneTitle => 'تغيير رقم الجوال بانتظار التوثيق';

  @override
  String pendingPhoneMessage(String phone) {
    return 'أدخل رمز التحقق المرسل إلى $phone لإكمال تغيير رقم الجوال.';
  }

  @override
  String get enterOtpTitle => 'توثيق رقم الجوال الجديد';

  @override
  String get otpLabel => 'رمز التحقق';

  @override
  String get verifyCode => 'تحقق من الرمز';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get cancelChange => 'إلغاء التغيير';

  @override
  String get emailChangeRequested => 'افتح البريد الجديد واضغط رابط التوثيق.';

  @override
  String get phoneCodeSent => 'تم إرسال رمز تحقق إلى رقم الجوال الجديد.';

  @override
  String get phoneVerified => 'تم تغيير رقم الجوال وتوثيقه.';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get phase4WheelTitle => 'خلّ العجلة تختار';

  @override
  String get phase4WheelSubtitle => 'أضف أماكنك المفضلة إلى العجلة.';

  @override
  String get phase4ManageOptions => 'إدارة الخيارات';

  @override
  String get phase4WheelLoading => 'جارٍ تحميل الخيارات المحفوظة';

  @override
  String get phase4WheelSpinning => 'العجلة تدور…';

  @override
  String get phase4WheelEmpty => 'أضف خيارين لتبدأ أول دورة.';

  @override
  String get phase4WheelNumbered => 'تجد الأسماء كاملة في إدارة الخيارات.';

  @override
  String get phase4WheelManyOptions =>
      'افتح إدارة الخيارات لعرض القائمة كاملة.';

  @override
  String get phase4RemoveTitle => 'هل تريد إزالة هذا الخيار؟';

  @override
  String get phase4OptionName => 'اسم الخيار';

  @override
  String get phase4SavedOptions => 'الخيارات المحفوظة';

  @override
  String get phase4PickerLoading => 'جارٍ تحميل التفضيلات';

  @override
  String get phase4PickerIntro =>
      'اختر ما يناسبك من التفضيلات، أو اترك الاختيار لنا.';

  @override
  String get phase4PickerSelecting => 'جارٍ اختيار مطعم…';

  @override
  String get phase4ResetPreferences => 'إعادة ضبط التفضيلات';

  @override
  String get phase4Neighborhoods => 'الأحياء';

  @override
  String get phase4ViewDetails => 'عرض تفاصيل المطعم';

  @override
  String get phase4ChooseAgain => 'اختر مرة أخرى';

  @override
  String get accountLanguage => 'اللغة';

  @override
  String get accountLanguageEnglish => 'الإنجليزية';

  @override
  String get accountLanguageArabic => 'العربية';

  @override
  String get languageSaveError =>
      'تم تغيير اللغة لهذه الزيارة. اضغط مرة أخرى لحفظها على هذا الجهاز.';

  @override
  String get accountTheme => 'المظهر';

  @override
  String get accountThemeLight => 'فاتح';

  @override
  String get accountThemeDark => 'داكن';

  @override
  String get accountThemeAutomatic => 'تلقائي';

  @override
  String get themeSaveError =>
      'تم تغيير المظهر لهذه الزيارة. اضغط مرة أخرى لحفظه على هذا الجهاز.';

  @override
  String get accountEditProfile => 'تعديل الملف الشخصي';

  @override
  String get accountEmailVerified => 'البريد الإلكتروني موثّق';

  @override
  String get accountEmailUnverified => 'البريد الإلكتروني بانتظار التوثيق';

  @override
  String get accountLogoutTitle => 'هل تريد تسجيل الخروج من ثريا؟';

  @override
  String get accountLogoutBody =>
      'ستجد مطاعمك المحفوظة ومراجعاتك عند تسجيل الدخول مجددًا.';

  @override
  String get profileContactsTitle => 'معلومات التواصل';

  @override
  String get profileEmailSheetTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String get profileEmailSheetHint =>
      'افتح رابط التوثيق المرسل إلى هذا العنوان. يظل بريدك الحالي نشطًا إلى أن تؤكّد البريد الجديد.';

  @override
  String get profileCheckEmail => 'التحقّق من حالة التوثيق';

  @override
  String get profileEmailNotConfirmed =>
      'لم يصل تأكيد التوثيق بعد. إذا انتهت صلاحية الرابط أو استُخدم، اطلب رابطًا جديدًا.';

  @override
  String get profileEmailLinkExpired =>
      'انتهت صلاحية الرابط. اطلب رابطًا جديدًا للمتابعة.';

  @override
  String get profileSendEmailLink => 'إرسال رابط التوثيق';

  @override
  String get profileSendPhoneCode => 'إرسال الرمز';

  @override
  String get profilePhoneSheetTitle => 'وثّق رقم جوالك الجديد';

  @override
  String get profilePhoneSheetHint =>
      'أدخل الرمز المرسل إلى هذا الرقم. يظل رقمك الحالي نشطًا إلى أن يكتمل التوثيق.';

  @override
  String get profilePhoneCodeInvalid =>
      'الرمز غير صحيح. تحقّق منه وحاول مجددًا.';

  @override
  String get profilePhoneCodeExpired =>
      'انتهت صلاحية الرمز. اطلب رمزًا جديدًا.';

  @override
  String get profileContactUnavailable =>
      'تعذّر بدء التوثيق. تحقّق من بيانات التواصل وحاول مجددًا.';

  @override
  String get profileContactInUse => 'بيانات التواصل هذه مستخدمة بالفعل.';

  @override
  String get profileSaving => 'جارٍ الحفظ…';

  @override
  String get profileVerifiedStatus => 'موثّق';

  @override
  String get profileNeedsVerification => 'بحاجة إلى توثيق';

  @override
  String get profileFavoriteRemoveTitle => 'هل تريد إزالة المطعم المحفوظ؟';

  @override
  String get profileRemoveFavorite => 'إزالة من المفضلة';

  @override
  String profilePhoneResendIn(int seconds) {
    return 'إعادة إرسال الرمز بعد $seconds ث';
  }

  @override
  String get profileEditReview => 'تعديل المراجعة';

  @override
  String get profileReviewUpdated => 'تم تحديث مراجعتك.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get privacyComplaint => 'تقديم شكوى إلى سدايا';

  @override
  String get legalLinkUnavailable => 'تعذّر فتح الرابط. يمكنك نسخه أدناه.';

  @override
  String get privacyIntro =>
      'تُشغّل thuraya.rd تطبيق ثريا وموقعه الإلكتروني، وهي جهة التحكم المسؤولة عن معالجة بياناتك الشخصية. يمكنك استكشاف المطاعم والمقاهي دون إنشاء حساب، وتصفّح الخريطة دون مشاركة موقع جهازك.\n\nخياراتك. يمكنك رفض مشاركة موقعك أو صورك، كلٌّ على حدة. ويبقى بإمكانك البحث حسب الحي أو نشر تقييم دون صور.\n\nللاستفسار عن الخصوصية أو لطلب الدعم أو تقديم بلاغ، راسلنا عبر البريد الإلكتروني.';

  @override
  String get privacyBrowsingTitle => 'عند البحث وتصفّح الخريطة';

  @override
  String get privacyBrowsing =>
      'البحث والخريطة. نرسل إلى خادمنا كلمات البحث وخيارات التصفية وحدود المنطقة المعروضة على الخريطة لنعرض لك النتائج المناسبة. يتلقى مزوّدو الخرائط طلبات لعرض تلك المنطقة، وقد تدلّ هذه الطلبات على مكانك إذا وسّطت الخريطة حول موقعك.\n\nموقعك الحالي. عندما تطلب تحديد موقعك وتمنح الإذن، يحصل التطبيق على موقعك الحالي الذي قد يكون دقيقاً. نستخدمه للتحقق من أن الموقع ضمن نطاق الخدمة ولتوسيط الخريطة. لا يطلب التطبيق تتبّع موقعك باستمرار في الخلفية. يمكنك إلغاء الإذن من إعدادات الجهاز أو المتصفح وتحريك الخريطة يدوياً.\n\nعمليات البحث الأخيرة. يحتفظ جهازك أو متصفحك بآخر ثماني عمليات بحث كحد أقصى. يمكنك حذف أيّ منها أو مسح القائمة من شاشة البحث. يقتصر أثر ذلك على القائمة المحلية. ونحفظ على جهازك أيضاً اللغة والمظهر وبيانات جلسة الدخول لتذكّر اختياراتك.';

  @override
  String get privacyAccountTitle => 'عند إنشاء حساب أو تسجيل الدخول';

  @override
  String get privacyAccount =>
      'يتطلب التسجيل رقم جوال سعودياً واسماً وبريداً إلكترونياً. نتحقق من الرقم برمز يُرسل في رسالة نصية ويُستخدم لمرة واحدة. نعالج معرّفات الحساب وحالة التحقق وطلبات التحقق والتغييرات على بيانات التواصل لإدارة الدخول. ونرسل رابطاً عند طلب تأكيد بريدك الإلكتروني أو تغييره.\n\nإذا لم تقدّم هذه البيانات، يمكنك مواصلة التصفّح، لكن لن تتمكن من إنشاء حساب أو نشر تقييم أو حفظ المفضلة أو استخدام العجلة المرتبطة بالحساب.';

  @override
  String get privacyPublicTitle => 'ما الذي يراه الآخرون؟';

  @override
  String get privacyPublic =>
      'التقييمات علنية. بعد اجتياز المراجعة، قد يظهر اسمك في الحساب وصورة ملفك الشخصي إن وجدت وعدد النجوم وتاريخ النشر والتعليق. لا تظهر أي صورة مرفقة قبل موافقة الإدارة عليها. يمكن للزوار الاطلاع على التقييمات دون تسجيل الدخول. وقد تظهر الصور أيضاً في معرض المطعم أو المقهى. لا نعرض رقم جوالك أو بريدك الإلكتروني ضمن بيانات التقييم العامة.\n\nإضافة التعليق والصور اختيارية. نعالج الصور التي تختارها لإعداد نسخ للعرض. تحقّق من خلوّها من الوجوه والإيصالات والتفاصيل الخاصة قبل نشرها. قد يحفظ الآخرون نسخاً من المحتوى العام، ولا يمكننا استرجاع نسخ يحتفظون بها خارج خدمتنا.';

  @override
  String get privacyFeaturesTitle => 'كيف نستخدم بيانات الميزات الأخرى؟';

  @override
  String get privacyFeatures =>
      'المفضلة والاختيارات. نربط المفضلة وخيارات العجلة ونتائج التدوير بحسابك. حذف خيار من العجلة يستبعده من التدويرات اللاحقة، وقد يبقى ضمن نتائج سابقة. تجنّب كتابة معلومات خاصة في أسماء الخيارات.\n\nتختار ميزة «اختر لي مطعم» عشوائياً من الأماكن المطابقة للفئات ومستويات الأسعار والأحياء التي حدّدتها. وتختار العجلة عشوائياً من الخيارات النشطة. هذه اقتراحات لا تؤثر في أهليتك للحصول على أي خدمة.\n\nالأمان والدعم. تتلقى خوادمنا بيانات اتصال مثل عنوان بروتوكول الإنترنت ومعلومات المتصفح أو التطبيق وأوقات الطلبات والأخطاء. نستخدم سجلات الجلسات ومحاولات التحقق لحماية الحسابات والحد من إساءة الاستخدام. وعند طلب الدعم أو تقديم بلاغ، نستخدم بيانات التواصل والرسالة والأدلة ذات الصلة للتحقق والرد.';

  @override
  String get privacyBasisTitle => 'المسوّغات النظامية للمعالجة';

  @override
  String get privacyBasis =>
      'تقديم الخدمة. نعتمد على تنفيذ اتفاقنا معك لتقديم الميزات التي تطلبها، ومنها البحث والدخول وحفظ الاختيارات ونشر التقييمات. ونعتمد على موافقتك لاستخدام موقع الجهاز اختيارياً. ويمكنك أيضاً سحب موافقتك بمراسلتنا عبر البريد الإلكتروني.\n\nالحماية والالتزامات النظامية. حيث يسمح النظام، نستند إلى مصلحتنا المشروعة لحماية الخدمة ومعالجة الإساءة بعد موازنتها مع حقوقك ودون معالجة بيانات حساسة على هذا الأساس. ونعالج البيانات أيضاً للوفاء بالتزاماتنا النظامية. سنوضّح أي غرض جديد غير مرتبط بالغرض الأصلي قبل استخدام بياناتك له، ونطلب موافقتك عند اللزوم.';

  @override
  String get privacySharingTitle => 'من يتلقى بياناتك؟';

  @override
  String get privacySharing =>
      'بعد موافقتك في كل مرة، قد نرسل التعليق ونسخًا معاد ترميزها من الصور إلى OpenAI لرصد المحتوى المسيء. قد تتم المعالجة خارج المملكة. لا نرفق بيانات حسابك. يمكنك الرفض واختيار المراجعة اليدوية. نفحص الكلمات محليًا أيضًا، وتتخذ الإدارة القرارات المتعلقة بالحسابات.\n\nيعالج مزوّدو الاستضافة والتخزين سجلات الخدمة والصور لحسابنا. تتولى Authentica التحقق من أرقام الجوال، ونستخدم خدمة Gmail من Google لرسائل التحقق والدعم. ونفصح للجهات المختصة عما يلزمنا النظام بالإفصاح عنه.\n\nقد تتلقى OpenFreeMap ومزوّدو الخطوط والبرمجيات على الويب عنوان اتصالك وطلبات تحميل الموارد. عند فتح الاتجاهات أو قوائم الطعام أو مشاركة مكان، قد تصل تفاصيل المكان التي ترسلها إلى الخدمة الخارجية أو المستلم. تطبّق الخدمات الخارجية سياساتها الخاصة.\n\nالمعالجة خارج المملكة. قد تُعالج خدمات الاستضافة والبريد والخرائط بيانات خارج المملكة العربية السعودية. نقتصر في عمليات النقل التي نرتّبها على البيانات اللازمة ونطبّق الضمانات النظامية.';

  @override
  String get privacyStorageTitle => 'التخزين والإتلاف';

  @override
  String get privacyStorage =>
      'نحفظ السجلات في قاعدة بيانات والصور في مخزن ملفات. نستخدم ضوابط للوصول واتصالات مشفّرة ونخزّن بصمات رقمية لرموز تجديد الجلسة. نحتفظ ببيانات الحساب والاختيارات ما دمنا نحتاجها لخدمة حسابك، وبالتقييمات ما دامت منشورة، وبسجلات الأمان والدعم بقدر الحاجة للتحقق من المشكلات أو تنفيذ التزام نظامي.\n\nعند انتهاء الحاجة، نتلف البيانات أو نزيل ما يعرّف بك على نحو لا يمكن عكسه. نحتفظ بما يلزم نظاماً أو لدعوى قضائية منظورة للمدة اللازمة فقط.';

  @override
  String get privacyRightsTitle => 'حقوقك وتقديم الشكاوى';

  @override
  String privacyRights(String email) {
    return 'لك الحق في العلم بكيفية استخدام بياناتك والوصول إليها والحصول على نسخة مقروءة وطلب تصحيحها أو إكمالها أو تحديثها وطلب إتلافها وفق النظام. يمكنك سحب موافقتك في أي وقت دون المساس بمشروعية المعالجة السابقة. ويمارس الولي الشرعي الحقوق عند الاقتضاء.\n\nلحذف حسابك، افتح «بياناتي» ثم «إدارة الحساب» وأكّد الحذف برمز التحقق المرسل إلى جوالك. يمكنك أيضًا مراسلتنا على $email لممارسة حق أو طلب حذف حسابك وبياناته بما فيها التقييمات والصور. حدّد الحساب وطلبك ولا ترسل رمز التحقق. قد نتحقق من هويتك وسنوضح أي قيود على تنفيذ الطلب. تسجيل الخروج لا يحذف الحساب.\n\nنعالج الطلب دون تأخير خلال ٣٠ يوماً. يجوز تمديدها حتى ٣٠ يوماً إضافية في الحالات النظامية بعد إشعارك مسبقاً بالأسباب. يمكنك أيضاً تقديم شكوى إلى سدايا خلال ٩٠ يوماً من الواقعة أو علمك بها. ننشر تحديثات السياسة هنا ونطلب موافقة جديدة عند اللزوم.';
  }

  @override
  String get termsIntro =>
      'تنظّم هذه الشروط استخدامك لتطبيق ثريا وموقعه الإلكتروني اللذين تشغّلهما thuraya.rd.\n\nبموافقتك على هذه الشروط، تلتزم باتّباعها. اقرأ سياسة الخصوصية لمعرفة كيفية استخدام بياناتك. نطلب موافقتك بشكل مستقل عندما تتطلب معالجة بياناتك ذلك. إذا لم توافق على هذه الشروط، فلا تستخدم ثريا.';

  @override
  String get termsUseTitle => 'استخدام ثريا';

  @override
  String get termsUse =>
      'يساعدك تطبيق ثريا على اكتشاف المطاعم والمقاهي. يمكنك تصفّح الخريطة والبحث عن الأماكن وقراءة التقييمات كزائر. سجّل الدخول لحفظ المفضلة أو نشر تقييم أو إدارة العجلة.\n\nيجب أن تتوافر لديك الأهلية النظامية لإبرام هذه الاتفاقية. إذا كانت موافقة الولي الشرعي لازمة، فيجب أن يوافق وليّك على استخدامك الخدمة وأن يشرف على ذلك. قد نطلب ما يثبت صفته عند الحاجة.';

  @override
  String get termsAccountTitle => 'حسابك';

  @override
  String get termsAccount =>
      'استخدم رقم جوال سعودياً تحت سيطرتك وقدّم بيانات تسجيل صحيحة. احرص على تحديث بيانات التواصل. لا تشارك رمز الدخول أو رابط التحقق مع أحد. تواصل معنا فوراً إذا اشتبهت في أن شخصاً آخر يستخدم حسابك.';

  @override
  String get termsChoiceTitle => 'اختيار مكان';

  @override
  String get termsChoice =>
      'تختار ميزة «اختر لي مطعم» مكاناً عشوائياً من الأماكن المطابقة لخيارات التصفية، وتختار العجلة عشوائياً من خياراتك النشطة. لا يترتب على أيّ منهما حجز أو طلب طعام. قد يتكرر الاقتراح، وقد لا يوجد مكان يطابق بعض الخيارات.\n\nنجمة ثريا تقدير يمنحه فريق التحرير بصورة مستقلة عن تقييم ثريا الرقمي وتقييمات المستخدمين. وقد تتغيّر المراتب في قائمة «الترند». لا يضمن أيّ من هذه المؤشرات جودة المكان أو سلامته أو توافر الخدمة فيه.';

  @override
  String get termsReviewsTitle => 'نشر التقييمات والصور';

  @override
  String get termsReviews =>
      'عليك الموافقة على هذه الشروط قبل النشر. قيّم فقط الأماكن التي جرّبتها بنفسك. يمكنك نشر تقييم واحد لكل فرع وإضافة تعليق وما يصل إلى ثلاث صور. قد يؤثر تقييمك في متوسط تقييمات المستخدمين للمكان.\n\nقد يظهر للعموم بعد المراجعة اسمك في الحساب وصورة ملفك الشخصي إن وجدت وعدد النجوم والتاريخ والتعليق. تراجع الإدارة كل صورة قبل نشرها. وقد تظهر صورك أيضاً في معرض المكان. راجع الصورة كاملة قبل رفعها.';

  @override
  String get termsCommunityTitle => 'قواعد المشاركة';

  @override
  String get termsCommunity =>
      'اكتب بصدق. صِف تجربتك الشخصية. يُحظر نشر تقييمات وهمية أو قبول مقابل لمنح تقييم محدد أو تنسيق التقييمات مع الآخرين أو انتحال صفة شخص آخر أو تقييم منشأة تملكها أو تعمل لديها. أفصح عن أي صلة شخصية أو تجارية قد تؤثر في رأيك.\n\nاحترم الآخرين. يمكنك انتقاد وجبة أو خدمة. يُحظر التهديد والمضايقة والتمييز والتحريض على الكراهية أو العنف وتوجيه اتهامات تعلم أنها كاذبة ونشر محتوى جنسي صريح أو استغلالي أو مخالف للنظام. يُحظر أي محتوى يضر بالأطفال أو يستغلهم.\n\nاحمِ الخصوصية. لا تنشر إلا ما تملك حق نشره. استأذن من يمكن التعرّف عليهم في الصور أو اطمس ملامحهم. لا تنشر محادثات خاصة أو بيانات تواصل شخصية أو معلومات دفع أو إيصالات تكشف هوية أي شخص.\n\nاستخدم الخدمة بنزاهة. يُحظر إرسال الرسائل المزعجة أو الإعلان عبر التقييمات أو التلاعب بالترتيب أو جمع بيانات الآخرين الشخصية أو إساءة استخدام رموز التحقق أو تعطيل الخدمة أو التحايل على قيود الحساب.';

  @override
  String get termsReportingTitle => 'كيف تقدّم بلاغاً؟';

  @override
  String termsReporting(String email) {
    return 'استخدم قائمة التقييم أو الصورة للإبلاغ عن المحتوى أو حظر صاحبه. قد نخفي المحتوى أثناء التحقيق. يمكنك أيضًا التواصل معنا دون تسجيل الدخول.\n\nللإبلاغ عن تقييم أو صورة أو حساب أو انتهاك لحق أو خطأ في بيانات مكان، راسلنا على $email. اذكر اسم المكان وصِف محل البلاغ وسببه وأرفق الأدلة ذات الصلة إن وجدت. احجب أي بيانات شخصية لا تتعلق بالبلاغ. يمكنك تقديم بلاغ دون حساب في ثريا.';
  }

  @override
  String get termsContentTitle => 'حقوق المحتوى';

  @override
  String get termsContent =>
      'تحتفظ بحقوقك في محتواك. تمنح thuraya.rd ترخيصاً غير حصري يسري في جميع أنحاء العالم دون مقابل لتخزين المحتوى ونسخه وتغيير أبعاد الصور وعرضه لتشغيل ثريا. يقتصر استخدام مزوّدي الخدمات العاملين لحسابنا على هذه الأغراض. قد نعرض صورة من تقييمك في معرض المكان دون تقديمها على أنها صورة رسمية منه.\n\nينتهي الترخيص عند إزالة المحتوى، باستثناء النسخ التي يلزمنا النظام بالاحتفاظ بها. قد يكون الآخرون قد نسخوا منشوراتك العلنية. تعود حقوق العلامات والبرمجيات والمحتوى التحريري والخرائط إلى أصحابها. التزم بالتراخيص وإشعارات نسب الحقوق الظاهرة في الخدمة.';

  @override
  String get termsEnforcementTitle =>
      'التعامل مع المخالفات والاعتراض وإنهاء الاستخدام';

  @override
  String termsEnforcement(String email) {
    return 'يجوز لنا مراجعة البلاغات وإزالة المحتوى أو تقييد الحسابات لمعالجة المخالفات أو حماية المستخدمين أو الالتزام بالنظام. قد تتطلب المخاطر الجسيمة تدخلاً فورياً. للاعتراض، راسلنا موضحاً القرار وأسباب اعتراضك. سنراجع ملابسات الحالة ونردّ عليك حيث يسمح النظام.\n\nيمكنك التوقف عن استخدام ثريا متى شئت. يمكنك حذف حسابك من «إدارة الحساب» في «بياناتي». لطلب إزالة محتواك أو حذف حسابك والبيانات المرتبطة به، راسلنا على $email. قد نتحقق من ملكية الحساب. توضّح سياسة الخصوصية ضوابط الاحتفاظ بالبيانات وحقوقك.';
  }

  @override
  String get termsVenuesTitle => 'المطاعم والمقاهي والخدمات الخارجية';

  @override
  String get termsVenues =>
      'قد تتغيّر قوائم الطعام والأسعار وأوقات العمل وبيانات الخرائط. تحقّق منها مباشرة مع المكان، خصوصاً المكوّنات ومسببات الحساسية والمتطلبات الغذائية. عند فتح قائمة طعام خارجية أو خدمة للاتجاهات، تسري شروط مزوّد الخدمة. كل منشأة مسؤولة عمّا تقدّمه، ونظل مسؤولين عن التزاماتنا النظامية.';

  @override
  String get termsChangesTitle => 'التعديلات والنزاعات';

  @override
  String get termsChanges =>
      'سننشر الشروط المحدّثة ونبلغك بالتعديلات الجوهرية قبل سريانها ونطلب موافقتك مجدداً عند اللزوم. تخضع هذه الشروط لأنظمة المملكة العربية السعودية مع مراعاة الأحكام الإلزامية. يمكنك التواصل معنا لتسوية أي خلاف أو اللجوء إلى الجهة أو المحكمة المختصة. لا تحدّ هذه الشروط من أي حق أو مسؤولية لا يجوز استبعادها نظاماً.';

  @override
  String get branchContacts => 'التواصل مع الفرع';

  @override
  String get branchHoursAndContacts => 'ساعات العمل والتواصل';

  @override
  String get branchZoomIn => 'قرّب الخريطة أو حدّد خيارات البحث لعرض الفروع.';

  @override
  String get branchSelector => 'اختر الفرع';

  @override
  String get branchUnavailable => 'الفرع غير متاح حالياً';

  @override
  String get branchHours => 'ساعات العمل';

  @override
  String get branchClosed => 'مغلق';

  @override
  String get branchNextDay => 'اليوم التالي';

  @override
  String branchCountLabel(int count) {
    return 'عدد الفروع $count';
  }

  @override
  String get visitedThisBranch => 'تمت زيارة هذا الفرع من ثريا';

  @override
  String visitedOtherBranch(String name) {
    return 'تمت مراجعة هذا المطعم من ثريا في فرع $name';
  }

  @override
  String get branchSun => 'الأحد';

  @override
  String get branchMon => 'الإثنين';

  @override
  String get branchTue => 'الثلاثاء';

  @override
  String get branchWed => 'الأربعاء';

  @override
  String get branchThu => 'الخميس';

  @override
  String get branchFri => 'الجمعة';

  @override
  String get branchSat => 'السبت';

  @override
  String get branchAllDay => 'على مدار الساعة';

  @override
  String get branchContactError => 'تعذّر فتح وسيلة التواصل';

  @override
  String branchDistance(String distance) {
    return '$distance كم';
  }
}

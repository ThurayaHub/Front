// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get discoveryClearQuery => 'Clear search';

  @override
  String get discoveryRecent => 'Recent searches';

  @override
  String get discoveryRemoveRecent => 'Remove recent search';

  @override
  String get discoveryExplore => 'Find somewhere new';

  @override
  String get discoveryHighlyRated => 'Highly rated';

  @override
  String get discoveryBrowseArea => 'Explore this map area';

  @override
  String get discoveryCuisines => 'Explore by cuisine';

  @override
  String get discoveryCurrentArea => 'Selected map area';

  @override
  String discoveryCityScope(String city) {
    return 'Across $city';
  }

  @override
  String discoveryCityAction(String city) {
    return 'Search all of $city';
  }

  @override
  String get discoverySearchArea => 'Search this area';

  @override
  String get discoveryMorePins => 'Load more pins';

  @override
  String get discoveryLoadMore => 'Load more results';

  @override
  String get discoveryMoreError => 'More matches couldn’t be loaded.';

  @override
  String get discoveryError => 'Search couldn’t load. Please try again.';

  @override
  String get discoveryNoResults => 'No restaurants match this search.';

  @override
  String get discoveryNoFilteredResults =>
      'No restaurants match these filters.';

  @override
  String get discoveryResetFilters => 'Clear filters';

  @override
  String get discoveryBroadenArea => 'Search the whole city';

  @override
  String get discoveryLoading => 'Finding restaurants';

  @override
  String discoveryLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results loaded',
      one: '1 result loaded',
    );
    return '$_temp0';
  }

  @override
  String get appTitle => 'Thuraya';

  @override
  String get back => 'Back';

  @override
  String get trendingTitle => 'Trending';

  @override
  String get trendingDescription => 'Trending restaurants';

  @override
  String get trendingEmpty => 'No trending restaurants right now';

  @override
  String get trendingLoadError =>
      'Trending restaurants cannot be loaded right now';

  @override
  String trendingRankLabel(int rank) {
    return 'Rank $rank';
  }

  @override
  String get activeNow => 'Active now';

  @override
  String get trendingRestaurantOneName => 'Ilia Diving';

  @override
  String get trendingRestaurantOneDetails => 'Seafood • Al Olaya';

  @override
  String get trendingRestaurantTwoName => 'Al Osool Roastery';

  @override
  String get trendingRestaurantTwoDetails => 'Specialty coffee • Al Malqa';

  @override
  String get trendingRestaurantThreeName => 'Locomotive';

  @override
  String get trendingRestaurantThreeDetails =>
      'Fine desserts • Al Sulaymaniyah';

  @override
  String get restaurantOneCategory => 'Seafood';

  @override
  String get restaurantOneNeighborhood => 'Al Olaya';

  @override
  String get restaurantOneDescription =>
      'Ilia Diving offers an exceptional seafood experience blending contemporary global flavors with classic coastal touches, in a refined atmosphere with attentive service for guests seeking something distinctive.';

  @override
  String get restaurantTwoCategory => 'Specialty coffee';

  @override
  String get restaurantTwoNeighborhood => 'Al Malqa';

  @override
  String get restaurantTwoDescription =>
      'Al Osool Roastery offers a specialty coffee experience with close attention to every detail, from selecting and roasting the beans to serving them in a calm, modern setting for coffee lovers.';

  @override
  String get restaurantThreeCategory => 'Fine desserts';

  @override
  String get restaurantThreeNeighborhood => 'Al Sulaymaniyah';

  @override
  String get restaurantThreeDescription =>
      'Locomotive presents an inventive selection of carefully prepared fine desserts, with balanced flavors and elegant presentation in a warm setting for memorable gatherings.';

  @override
  String get saveRestaurant => 'Save restaurant';

  @override
  String get thurayaStar => 'Thuraya Star';

  @override
  String get thurayaStarDescription =>
      'Awarded the star of excellence for culinary creativity';

  @override
  String get thurayaRatingLabel => 'Thuraya rating';

  @override
  String userReviewCount(int count) {
    return '$count user reviews';
  }

  @override
  String get call => 'Call';

  @override
  String get directions => 'Directions';

  @override
  String get share => 'Share';

  @override
  String get directionsUnavailable => 'Directions cannot be opened right now.';

  @override
  String get shareUnavailable => 'This restaurant cannot be shared right now.';

  @override
  String get aboutRestaurant => 'About the restaurant';

  @override
  String get photos => 'Photos';

  @override
  String get overviewTab => 'Overview';

  @override
  String get detailsThurayaTab => 'Thuraya Review';

  @override
  String get detailsMenuTab => 'Menu';

  @override
  String get detailsViewAllPhotos => 'View all photos';

  @override
  String get detailsWhatWeTried => 'What We Tried';

  @override
  String get detailsThurayaRating => 'Thuraya Rating';

  @override
  String get detailsThurayaAverage => 'Overall average';

  @override
  String get detailsTaste => 'Taste';

  @override
  String get detailsQualityForPrice => 'Food Quality for Price';

  @override
  String get detailsAtmosphere => 'Atmosphere';

  @override
  String get detailsService => 'Service';

  @override
  String get detailsOpenMenu => 'Open digital menu';

  @override
  String get detailsNoMenu => 'This restaurant hasn’t shared a menu yet.';

  @override
  String get detailsMenuUnavailable => 'The menu link couldn’t be opened.';

  @override
  String get reviewAddPhotos => 'Add photos (optional)';

  @override
  String get reviewRemovePhoto => 'Remove photo';

  @override
  String get reviewPhotoPickerError =>
      'Photos couldn’t be opened. Please try again.';

  @override
  String get reviewPhotoSizeError => 'Choose up to three photos, 5 MB each.';

  @override
  String get detailsNoThurayaEvaluation =>
      'Thuraya hasn’t reviewed this restaurant yet.';

  @override
  String get detailsNoThurayaHint =>
      'Once we do, you’ll find the dishes we tried and our ratings here.';

  @override
  String get detailsAwardExplanation =>
      'A distinction awarded by Thuraya to selected restaurants.';

  @override
  String get detailsOptionalComment => 'Your comment (optional)';

  @override
  String get detailsPreviousPhoto => 'Previous photo';

  @override
  String get detailsNextPhoto => 'Next photo';

  @override
  String get detailsRestaurantPhotos => 'Restaurant photos';

  @override
  String get detailsGuestPhotos => 'Guest photos';

  @override
  String get detailsGuestPhoto => 'Guest photo';

  @override
  String get detailsWriteReviewAction => 'Write review';

  @override
  String detailsRatingValue(String rating) {
    return '$rating out of 5';
  }

  @override
  String get detailsEmptyOverview =>
      'More details will appear here as they become available.';

  @override
  String get detailsRatingBreakdown => 'Rating breakdown';

  @override
  String detailsReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String detailsRatingBreakdownValue(int rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return 'Rating $rating out of 5, $_temp0';
  }

  @override
  String get communityRating => 'Community rating';

  @override
  String get restaurantHighlights => 'Restaurant highlights';

  @override
  String get restaurantInformation => 'Restaurant information';

  @override
  String get restaurantLocation => 'Location';

  @override
  String get cuisines => 'Cuisines';

  @override
  String get price => 'Price';

  @override
  String get outOfFive => 'out of 5';

  @override
  String get readMore => 'Read more';

  @override
  String get showLess => 'Show less';

  @override
  String get noPhotosAvailable => 'No restaurant photos yet';

  @override
  String get noPhotosAvailableSubtitle =>
      'Photos will appear here when they become available.';

  @override
  String get thurayaStarMeaning => 'What is the Thuraya Star?';

  @override
  String get thurayaStarMeaningDescription =>
      'The Thuraya Star is an exclusive distinction awarded by Thuraya. It is separate from Thuraya\'s numerical evaluation and community ratings.';

  @override
  String photoPosition(int current, int total) {
    return 'Photo $current of $total';
  }

  @override
  String get viewAll => 'View all';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get openRestaurantReviews => 'View user reviews';

  @override
  String ratingCount(int count) {
    return '$count reviews';
  }

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get loadingReviews => 'Loading reviews...';

  @override
  String get reviewsLoadError => 'Reviews could not be loaded.';

  @override
  String get homeSearchHint => 'Find a restaurant or café';

  @override
  String get homeAwardOnly => 'Thuraya Star only';

  @override
  String get homeAwardHint => 'Awarded by Thuraya';

  @override
  String homeShowResultsCount(int count) {
    return 'Show results ($count)';
  }

  @override
  String get homeCategoryChinese => 'Chinese';

  @override
  String get homeCategoryAsian => 'Asian';

  @override
  String get homeCategorySaudi => 'Saudi';

  @override
  String get homeCategoryGulf => 'Gulf';

  @override
  String get homeCategoryAmerican => 'American';

  @override
  String get homeCategoryItalian => 'Italian';

  @override
  String get homeCategoryIndian => 'Indian';

  @override
  String get homeCategoryJapanese => 'Japanese';

  @override
  String get homeCategoryCafe => 'Café';

  @override
  String get homeCategoryOther => 'Other';

  @override
  String get homePriceBudget => 'Budget';

  @override
  String get homePriceModerate => 'Moderate';

  @override
  String get homePriceUpscale => 'Upscale';

  @override
  String get homePricePremium => 'Premium';

  @override
  String get homeViewDetails => 'View details';

  @override
  String get homeRestaurantType => 'Restaurant';

  @override
  String homeMinimumRatingOption(int rating) {
    return 'At least $rating out of 5';
  }

  @override
  String get searchRestaurant => 'Search for a restaurant...';

  @override
  String get closeSearch => 'Close search';

  @override
  String get filterRestaurants => 'Filter restaurants';

  @override
  String get searchFiltersTitle => 'Filters';

  @override
  String get homeFilterReset => 'Reset';

  @override
  String get priceFilter => 'Price range';

  @override
  String get categoryFilter => 'Cuisine and categories';

  @override
  String get ratingFilter => 'Minimum user rating';

  @override
  String get minimumRatingHint => 'Minimum rating';

  @override
  String get hasThurayaRatingFilter => 'Thuraya evaluations';

  @override
  String get showResults => 'Show results';

  @override
  String get clearAll => 'Clear all';

  @override
  String get mapView => 'Map';

  @override
  String get listView => 'List';

  @override
  String restaurantResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants',
      one: '1 restaurant',
    );
    return '$_temp0';
  }

  @override
  String get noSearchResultsTitle => 'We couldn\'t find matching restaurants';

  @override
  String get noSearchResultsSubtitle =>
      'Try changing your search or removing some filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get searchResultsError => 'Search results could not be loaded';

  @override
  String get filterOptionsError => 'Filter choices could not be loaded';

  @override
  String get activeFilters => 'Active filters';

  @override
  String get currentLocation => 'Current location';

  @override
  String get locatingCurrentLocation => 'Finding your current location';

  @override
  String get locationPermissionDenied => 'Location permission was denied';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location access is blocked. You can enable it in Settings.';

  @override
  String get locationServicesDisabled => 'Location services are turned off';

  @override
  String get locationUnavailable =>
      'We couldn\'t find your location right now. Please try again.';

  @override
  String get restaurantMarkersUnavailable =>
      'Restaurants cannot be loaded on the map right now';

  @override
  String get loadingRestaurantDetails => 'Loading restaurant details...';

  @override
  String get restaurantDetailsUnavailable =>
      'Restaurant details cannot be loaded right now';

  @override
  String get retry => 'Try again';

  @override
  String serviceAvailableInRegion(String region) {
    return 'The service is currently available only in $region';
  }

  @override
  String get settings => 'Settings';

  @override
  String get homeRestaurantName => 'Nozomi';

  @override
  String get homeRestaurantCategory => 'Contemporary Japanese cuisine';

  @override
  String get homeRestaurantNeighborhood => 'Al Olaya';

  @override
  String get homeRestaurantDescription =>
      'Nozomi offers a refined contemporary Japanese dining experience with elegant dishes, balanced flavors, and attentive service in a sophisticated atmosphere.';

  @override
  String minutesAway(int count) {
    return '$count min';
  }

  @override
  String get search => 'Search';

  @override
  String get trending => 'Trending';

  @override
  String get wheel => 'Wheel';

  @override
  String get wheelHeroTitle => 'Not sure? Leave it to us';

  @override
  String get wheelHeroSubtitle => 'Spin the wheel and try your luck';

  @override
  String get addWheelOption => 'Add an option';

  @override
  String get enterWheelOption => 'Enter an option name';

  @override
  String get duplicateWheelOption => 'This option already exists';

  @override
  String get minimumWheelOptions => 'Add at least two options';

  @override
  String get spinWheel => 'Spin the wheel';

  @override
  String get yourWheelChoice => 'Your choice is';

  @override
  String get wheelSpinAgain => 'Spin again';

  @override
  String get wheelDismissResult => 'Done';

  @override
  String get wheelEmptyState => 'Add your options and start spinning';

  @override
  String get removeWheelOption => 'Remove option';

  @override
  String get wheelNetworkError =>
      'The wheel could not connect right now. Please try again.';

  @override
  String get wheelBadRequestError =>
      'The wheel request could not be completed. Check the options and try again.';

  @override
  String get wheelForbiddenError =>
      'You do not have access to this wheel session.';

  @override
  String get wheelNotFoundError =>
      'This wheel session is no longer available. Please try again.';

  @override
  String get wheelInvalidResponseError =>
      'The wheel returned an unexpected result. Please try again.';

  @override
  String get chooseRestaurant => 'Choose a restaurant';

  @override
  String get chooseRestaurantNavigation => 'Pick one';

  @override
  String get account => 'Account';

  @override
  String get home => 'Home';

  @override
  String get loginTitle => 'Log in';

  @override
  String get authenticationWelcome => 'Welcome to Thuraya';

  @override
  String get loginSubtitle =>
      'Enter your mobile number to continue to Thuraya features that require an account.';

  @override
  String get phoneNumber => 'Mobile number';

  @override
  String get phoneNumberHint => '05XXXXXXXX';

  @override
  String get continueLabel => 'Continue';

  @override
  String get otpTitle => 'Verify mobile number';

  @override
  String get otpSubtitle =>
      'Enter the one-time code sent to your mobile number.';

  @override
  String otpSentTo(String phoneNumber) {
    return 'We sent a verification code to $phoneNumber';
  }

  @override
  String get otpCode => 'Verification code';

  @override
  String get otpHint => 'Enter the code';

  @override
  String get verifyOtp => 'Verify code';

  @override
  String get resendOtp => 'Resend code';

  @override
  String get otpSent => 'A new verification code was sent.';

  @override
  String get invalidOtp => 'Enter a valid verification code';

  @override
  String get otpTooManyRequests =>
      'Too many attempts. Please wait and try again.';

  @override
  String otpRetryIn(String time) {
    return 'Try again in $time';
  }

  @override
  String get otpUseExisting => 'I already have a code';

  @override
  String otpResendAfter(String time) {
    return 'Resend code in $time';
  }

  @override
  String get otpUnavailable =>
      'Phone verification is unavailable right now. Please try again.';

  @override
  String get registrationTitle => 'Complete registration';

  @override
  String get registrationSubtitle =>
      'This number is not registered. Complete your details to create a Thuraya account.';

  @override
  String get fullName => 'Name';

  @override
  String get emailAddress => 'Email address';

  @override
  String get createAccount => 'Create account';

  @override
  String get registrationAgreement => 'I agree to the following';

  @override
  String get registrationAgreementLabel =>
      'I agree to the Privacy Policy and Terms and Conditions';

  @override
  String get registrationAgreementRequired =>
      'Please check the box to agree and continue.';

  @override
  String get changePhoneNumber => 'Change mobile number';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidSaudiPhone =>
      'Enter a valid 10-digit Saudi mobile number starting with 05';

  @override
  String get invalidNameCharacters =>
      'Name can contain only Arabic or English letters and spaces';

  @override
  String get invalidEmailCharacters => 'Email contains invalid characters';

  @override
  String get emailAlreadyInUse => 'This email address is already in use';

  @override
  String maximumLengthExceeded(int maxLength) {
    return 'Maximum length is $maxLength characters';
  }

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get authenticationUnavailable =>
      'We couldn\'t complete login right now. Please try again.';

  @override
  String get accountGuestTitle => 'Welcome to Thuraya';

  @override
  String get accountGuestSubtitle =>
      'Log in to use favorites and features linked to your account.';

  @override
  String accountWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get accountAuthenticatedSubtitle =>
      'Your session is stored securely and protected Thuraya features are available.';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get loggingOut => 'Logging out...';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get favoriteUpdateUnavailable =>
      'Favorites cannot be updated right now. Please try again.';

  @override
  String get manageAccount => 'Manage account';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deletionWarning =>
      'This permanently deletes your profile, ratings, reviews, photos, favorites and wheel history. You’ll be signed out on all devices. This cannot be undone.';

  @override
  String get sendDeletionCode => 'Send verification code';

  @override
  String get confirmDeletion => 'Confirm account deletion';

  @override
  String get deletionCodeHint =>
      'Enter the code sent to your mobile number ending in';

  @override
  String get deletePermanently => 'Permanently delete account';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get deletionFailed =>
      'We couldn’t confirm deletion. Check your connection and try again.';

  @override
  String get deletionSupport =>
      'For help deleting your account, email thuraya.rd@gmail.com. Never share a verification code.';

  @override
  String get profileDetailsTitle => 'My details';

  @override
  String get myFavorites => 'My favorites';

  @override
  String get myReviews => 'My reviews';

  @override
  String get emailVerified => 'Verified';

  @override
  String get emailUnverified => 'Not Verified';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get resendVerificationEmail => 'Resend verification email';

  @override
  String resendVerificationEmailIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get sendingVerificationEmail => 'Sending verification email...';

  @override
  String get verificationEmailSent =>
      'Verification email sent. Open the link in the email, then return to Thuraya.';

  @override
  String get verificationEmailRateLimited =>
      'Please wait before requesting another verification email.';

  @override
  String get verificationEmailRequestFailed =>
      'We couldn\'t send the verification email. Please try again.';

  @override
  String reviewsWritten(int count) {
    return '$count reviews';
  }

  @override
  String get profileDetailsSubtitle => 'Your Thuraya account information';

  @override
  String get favoritesSubtitle => 'Restaurants you\'ve saved for easy access';

  @override
  String get myReviewsSubtitle => 'Your restaurant opinions and experiences';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailVerificationLabel => 'Email verification';

  @override
  String get notAdded => 'Not added';

  @override
  String memberSince(int year) {
    return 'Member since $year';
  }

  @override
  String get profileLoadError => 'Data could not be loaded';

  @override
  String get favoritesEmptyTitle =>
      'You don\'t have any favorite restaurants yet';

  @override
  String get favoritesEmptySubtitle =>
      'Save restaurants you like and find them here';

  @override
  String get reviewsEmptyTitle => 'You haven\'t written any reviews yet';

  @override
  String get reviewsEmptySubtitle =>
      'Try a restaurant and share your experience';

  @override
  String get exploreRestaurants => 'Explore restaurants';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get favoriteRemoveError =>
      'The restaurant could not be removed from favorites';

  @override
  String get refresh => 'Refresh';

  @override
  String get chooseStepOf => 'of';

  @override
  String get choosePriceTitle => 'What\'s your budget?';

  @override
  String get choosePriceSubtitle => 'Select the price level that suits you';

  @override
  String get chooseCategoryTitle => 'What are you craving today?';

  @override
  String get chooseCategorySubtitle =>
      'Choose one or more cuisines, or choose All';

  @override
  String get allCuisines => 'All';

  @override
  String get chooseNeighborhoodTitle => 'Where would you like to eat?';

  @override
  String get chooseNeighborhoodSubtitle =>
      'Choose a suitable neighborhood or neighborhoods';

  @override
  String get next => 'Next';

  @override
  String get selectionRequired => 'Choose at least one option to continue';

  @override
  String get searchNeighborhood => 'Search for a neighborhood...';

  @override
  String get selectedNeighborhoods => 'Selected neighborhoods';

  @override
  String get allNeighborhoods => 'All neighborhoods';

  @override
  String get allNeighborhoodsHint =>
      'Keep it open and we\'ll search every neighborhood';

  @override
  String get noNeighborhoodResults => 'No neighborhood matches that search';

  @override
  String get chooseLoading => 'One moment... Thuraya is choosing for you';

  @override
  String get recommendationTitle => 'Thuraya\'s choice for you';

  @override
  String get viewRestaurant => 'View restaurant';

  @override
  String get chooseAnother => 'Choose another restaurant';

  @override
  String get changeSelections => 'Change selections';

  @override
  String get noMatchTitle =>
      'We couldn\'t find a restaurant matching every choice';

  @override
  String get noMatchSubtitle => 'Broaden your choices and we\'ll choose again';

  @override
  String get editSelections => 'Edit selections';

  @override
  String get chooseLookupError =>
      'Restaurant choices cannot be loaded right now';

  @override
  String get chooseRequestError =>
      'A restaurant cannot be selected right now. Try again.';

  @override
  String get recommendedRestaurant => 'Recommended for you';

  @override
  String get writeYourReview => 'Write your review';

  @override
  String get yourRating => 'Your rating';

  @override
  String get reviewRatingBad => 'Bad';

  @override
  String get reviewRatingAcceptable => 'Acceptable';

  @override
  String get reviewRatingGood => 'Good';

  @override
  String get reviewRatingVeryGood => 'Very good';

  @override
  String get reviewRatingExcellent => 'Excellent';

  @override
  String get reviewCommentLabel => 'Your comment';

  @override
  String get reviewCommentHint =>
      'Tell us about your experience with the restaurant...';

  @override
  String get submitReview => 'Submit review';

  @override
  String get modAi =>
      'Allow OpenAI to check this comment and any photos for harmful content.';

  @override
  String get modManual =>
      'Optional. Without permission, an admin reviews your comment. Photos always need approval.';

  @override
  String get modHeld => 'Your review is waiting for approval.';

  @override
  String get modPhotosHeld => 'Rating published. Photos are awaiting approval.';

  @override
  String get modMenu => 'Report or block';

  @override
  String get modReview => 'Report review';

  @override
  String get modPhoto => 'Report photo';

  @override
  String get modAuthor => 'Report user';

  @override
  String get modBlock => 'Block user';

  @override
  String get modBlockHelp =>
      'Hide this person’s reviews and photos from your account? You can unblock them in Manage account.';

  @override
  String get modBlocked => 'Blocked users';

  @override
  String get modEmptyBlocks => 'You haven’t blocked anyone.';

  @override
  String get modUnblock => 'Unblock';

  @override
  String get modReason => 'Why are you reporting this?';

  @override
  String get modIndecency => 'Indecent content';

  @override
  String get modThreat => 'Threats or harassment';

  @override
  String get modPrivacy => 'Privacy violation';

  @override
  String get modFake => 'Fake review';

  @override
  String get modSpam => 'Advertising or spam';

  @override
  String get modIrrelevant => 'Unrelated to the venue';

  @override
  String get modOther => 'Other';

  @override
  String get modThanks => 'Report received. Our team will review it.';

  @override
  String get modHidden => 'Content hidden pending review.';

  @override
  String get modBlockedDone => 'User blocked.';

  @override
  String get modAlready => 'You already reported this item.';

  @override
  String get modOwn => 'You cannot report or block yourself.';

  @override
  String get modFailed =>
      'Couldn’t complete this action. Refresh and try again.';

  @override
  String get modBanned =>
      'Your account is suspended. For assistance or to appeal, email thuraya.rd@gmail.com.';

  @override
  String get modQueue => 'Content moderation';

  @override
  String get modEmpty => 'No content is awaiting review.';

  @override
  String get modBan => 'Suspend account';

  @override
  String get modBanHelp =>
      'This will end all sessions and prevent the user from signing in.';

  @override
  String get modBannedUsers => 'Suspended accounts';

  @override
  String get modRestoreUser => 'Lift suspension';

  @override
  String get modApprove => 'Approve';

  @override
  String get modDismiss => 'Dismiss reports';

  @override
  String get modRemove => 'Remove permanently';

  @override
  String get modRemoveHelp =>
      'This cannot be undone. Removing a review also deletes its photos.';

  @override
  String get modPending => 'Pending approval';

  @override
  String get modAiFlag => 'Flagged by OpenAI';

  @override
  String get modKeyword => 'Matched a filtered term';

  @override
  String get modUnavailable => 'AI check unavailable';

  @override
  String get modReported => 'Hidden after a report';

  @override
  String get modPreview => 'View photo';

  @override
  String get modApproved => 'Approved';

  @override
  String get modPhotoLabel => 'Review photo';

  @override
  String get modReportOnAuthor => 'User report';

  @override
  String get modUserAction => 'Account action';

  @override
  String get reviewCreatedSuccess => 'Your review was added successfully';

  @override
  String get reviewSubmitError =>
      'Your review could not be submitted right now. Please try again.';

  @override
  String get reviewDuplicateError =>
      'You have already reviewed this branch. You can edit your review in your account.';

  @override
  String get editProfileField => 'Edit';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get cancel => 'Cancel';

  @override
  String get verified => 'Verified';

  @override
  String get unverified => 'Not verified';

  @override
  String get editNameTitle => 'Edit name';

  @override
  String get editEmailTitle => 'Change email address';

  @override
  String get editPhoneTitle => 'Change mobile number';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get profileUpdateSuccess => 'Your profile was updated.';

  @override
  String get profileUpdateFailed =>
      'We couldn\'t update your profile. Please try again.';

  @override
  String get pendingEmailTitle => 'Email change pending';

  @override
  String pendingEmailMessage(String email) {
    return 'We sent a verification link to $email. Your current email remains active until you confirm it.';
  }

  @override
  String get pendingPhoneTitle => 'Mobile change pending';

  @override
  String pendingPhoneMessage(String phone) {
    return 'Enter the OTP sent to $phone to finish changing your mobile number.';
  }

  @override
  String get enterOtpTitle => 'Verify new mobile number';

  @override
  String get otpLabel => 'Verification code';

  @override
  String get verifyCode => 'Verify code';

  @override
  String get resendCode => 'Resend code';

  @override
  String get cancelChange => 'Cancel change';

  @override
  String get emailChangeRequested =>
      'Check the new inbox and open the verification link.';

  @override
  String get phoneCodeSent =>
      'A verification code was sent to the new mobile number.';

  @override
  String get phoneVerified => 'Your mobile number was changed and verified.';

  @override
  String get saving => 'Saving...';

  @override
  String get phase4WheelTitle => 'Decide with a spin';

  @override
  String get phase4WheelSubtitle => 'Put your favorites on the wheel.';

  @override
  String get phase4ManageOptions => 'Manage options';

  @override
  String get phase4WheelLoading => 'Loading saved options';

  @override
  String get phase4WheelSpinning => 'Spinning…';

  @override
  String get phase4WheelEmpty => 'Add two options to take your first spin.';

  @override
  String get phase4WheelNumbered => 'Find the full names in Manage options.';

  @override
  String get phase4WheelManyOptions =>
      'Open Manage options to see the full list.';

  @override
  String get phase4RemoveTitle => 'Remove this option?';

  @override
  String get phase4OptionName => 'Option name';

  @override
  String get phase4SavedOptions => 'Saved options';

  @override
  String get phase4PickerLoading => 'Loading preferences';

  @override
  String get phase4PickerIntro =>
      'Pick any preferences, or leave it open and we’ll choose for you.';

  @override
  String get phase4PickerSelecting => 'Finding a restaurant…';

  @override
  String get phase4ResetPreferences => 'Reset preferences';

  @override
  String get phase4Neighborhoods => 'Neighborhoods';

  @override
  String get phase4ViewDetails => 'View restaurant details';

  @override
  String get phase4ChooseAgain => 'Choose again';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountLanguageEnglish => 'English';

  @override
  String get accountLanguageArabic => 'Arabic';

  @override
  String get languageSaveError =>
      'Language changed for this visit. Tap again to save it on this device.';

  @override
  String get accountTheme => 'Theme';

  @override
  String get accountThemeLight => 'Light';

  @override
  String get accountThemeDark => 'Dark';

  @override
  String get accountThemeAutomatic => 'Automatic';

  @override
  String get themeSaveError =>
      'Theme changed for this visit. Tap again to save it on this device.';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountEmailVerified => 'Email verified';

  @override
  String get accountEmailUnverified => 'Email awaiting verification';

  @override
  String get accountLogoutTitle => 'Log out of Thuraya?';

  @override
  String get accountLogoutBody =>
      'Your saved restaurants and reviews will be here when you sign back in.';

  @override
  String get profileContactsTitle => 'Contact information';

  @override
  String get profileEmailSheetTitle => 'Check your inbox';

  @override
  String get profileEmailSheetHint =>
      'Open the verification link sent to this address. Your current email stays active until you confirm the new one.';

  @override
  String get profileCheckEmail => 'Check verification';

  @override
  String get profileEmailNotConfirmed =>
      'We haven’t received confirmation yet. If the link expired or was used, request a new link.';

  @override
  String get profileEmailLinkExpired =>
      'This link has expired. Request a new one to continue.';

  @override
  String get profileSendEmailLink => 'Send verification link';

  @override
  String get profileSendPhoneCode => 'Send code';

  @override
  String get profilePhoneSheetTitle => 'Verify your new mobile number';

  @override
  String get profilePhoneSheetHint =>
      'Enter the code sent to this number. Your current number stays active until verification succeeds.';

  @override
  String get profilePhoneCodeInvalid =>
      'That code is incorrect. Check it and try again.';

  @override
  String get profilePhoneCodeExpired =>
      'This code has expired. Request a new code.';

  @override
  String get profileContactUnavailable =>
      'We couldn’t start verification. Check the contact details and try again.';

  @override
  String get profileContactInUse => 'That contact detail is already in use.';

  @override
  String get profileSaving => 'Saving…';

  @override
  String get profileVerifiedStatus => 'Verified';

  @override
  String get profileNeedsVerification => 'Needs verification';

  @override
  String get profileFavoriteRemoveTitle => 'Remove saved restaurant?';

  @override
  String get profileRemoveFavorite => 'Remove from saved';

  @override
  String profilePhoneResendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get profileEditReview => 'Edit review';

  @override
  String get profileReviewUpdated => 'Your review was updated.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get privacyComplaint => 'File a complaint with SDAIA';

  @override
  String get legalLinkUnavailable =>
      'Couldn’t open the link. You can copy it below.';

  @override
  String get privacyIntro =>
      'thuraya.rd operates Thuraya and is responsible for how the app and website use your personal data. You can browse restaurants and cafés without an account. You can also explore the map without sharing your device’s location.\n\nYour choices. You can opt out of location access and photo sharing independently. If you decline, you can still search by neighborhood or post a rating without photos.\n\nEmail us about privacy, support or a report.';

  @override
  String get privacyBrowsingTitle => 'What you share when you browse';

  @override
  String get privacyBrowsing =>
      'Search and map. We send the words you search for, selected filters and the boundaries of the area being viewed to our server to return results. Map providers receive requests for that area. These requests can indicate where you are if you center the map on yourself.\n\nCurrent location. When you ask to find your location and grant permission, your device supplies a position, which may be precise. Thuraya uses that position to check service coverage and center the map. The app does not request continuous background tracking. You can withdraw permission in your device or browser settings and move the map manually.\n\nRecent searches. Your device or browser saves up to eight recent searches. You can remove individual entries or clear the list from search. This clears the local list only. We also store your language, theme and sign-in session locally so the app remembers them.';

  @override
  String get privacyAccountTitle => 'What you share when you sign in';

  @override
  String get privacyAccount =>
      'To register, we require a Saudi mobile number, a name and an email address. We use a one-time SMS code to verify the number. We process verification status, account identifiers, contact changes and verification requests to manage access. We send links when you ask to verify or change your email address.\n\nWithout these details, you can still browse, but you cannot create an account, post reviews, save favorites or use an account-linked wheel.';

  @override
  String get privacyPublicTitle => 'What others can see';

  @override
  String get privacyPublic =>
      'Reviews are public. If you post a rating, your account name, profile photo if available, rating, date and comment may appear once the review passes moderation. An admin must approve each photo before it appears. Visitors can see reviews without signing in. Photos may also appear in the venue’s gallery. Your phone number and email are not part of the public review.\n\nComments and photos are optional. We process the photos you select to create display copies. Check images for faces, receipts and personal details before posting. Others can save public content, and we cannot recall copies they control.';

  @override
  String get privacyFeaturesTitle => 'How other features use data';

  @override
  String get privacyFeatures =>
      'Favorites and choices. We associate favorites, wheel options and spin results with your account. Removing an option excludes it from future spins but can leave earlier results in the record. Keep private information out of option names.\n\n“Choose a Restaurant” picks at random from listings matching your selected categories, price levels and neighborhoods. The wheel randomly selects an active option. These are suggestions. They do not affect your eligibility for a service.\n\nSecurity and support. Our servers receive connection details such as IP addresses, browser or app information, request times and errors. We use session records and verification attempts to protect accounts and limit abuse. For support or reports, we use your contact details, message and relevant evidence to investigate and reply.';

  @override
  String get privacyBasisTitle => 'Why we may use this information';

  @override
  String get privacyBasis =>
      'Providing the service. We rely on our agreement with you to deliver the features you request, including searches, account access, saved choices and publishing reviews. We rely on consent for optional location access. You can also email us to withdraw consent.\n\nProtection and legal duties. Where permitted, we rely on legitimate interests to protect the service and address abuse, after weighing your rights and excluding sensitive data. We also use data to comply with legal obligations. We will explain any new, unrelated purpose before using your data for it and obtain consent where required.';

  @override
  String get privacySharingTitle => 'Who receives your information';

  @override
  String get privacySharing =>
      'With your permission for each submission, we may send the comment and re-encoded photos to OpenAI to check for harmful content. This may involve processing outside Saudi Arabia. We do not attach account details. You can decline and use manual review. We also filter words locally. Administrators make account decisions.\n\nHosting and storage providers process service records and images for us. Authentica handles mobile verification. Google’s Gmail service handles verification emails and support correspondence. We share information with authorities when legally required.\n\nOpenFreeMap and providers of web scripts and fonts may receive your IP address and resource requests. If you open directions, menus or the share sheet, the destination service or recipient may receive the venue details you send. External services apply their own policies.\n\nInternational processing. Hosting, email and map services may process data outside Saudi Arabia. For transfers we arrange, we limit data to what is necessary and use the protections required by Saudi law.';

  @override
  String get privacyStorageTitle => 'Storage and deletion';

  @override
  String get privacyStorage =>
      'We store records in a database and photos in file storage. We use access controls, encrypted connections and hashed session renewal tokens. We keep account data and saved choices while needed for your account, reviews while published, and security and support records only while needed to investigate issues or meet legal duties.\n\nWhen no longer needed, we delete the data or irreversibly anonymize it. Records required by law or pending court proceedings are retained only for the required period.';

  @override
  String get privacyRightsTitle => 'Your rights and complaints';

  @override
  String privacyRights(String email) {
    return 'You may ask how we use your data, access it and obtain a readable copy. You may also ask us to correct, complete, update or, where applicable, destroy it. You can withdraw consent at any time without affecting earlier lawful use. A legal guardian may act where required.\n\nTo delete your account, open My details, then Manage account and confirm by SMS. You can also email $email to exercise a right or request deletion of your account and associated data, including reviews and photos. Identify the account and the request. Never send a verification code. We may verify your identity. We will explain any limits. Signing out does not delete your account.\n\nWe act without delay, within 30 days. Where permitted, we may extend by up to 30 more days with advance notice and reasons. You can also file a complaint with SDAIA within 90 days of the incident or learning of it. We will publish updates here and seek fresh consent when required.';
  }

  @override
  String get termsIntro =>
      'These terms govern your use of the Thuraya app and website, operated by thuraya.rd.\n\nBy accepting these terms, you agree to follow them. Read the Privacy Policy to understand how we use your data. Where we need your consent to process data, we ask for it separately. If you do not agree to these terms, do not use Thuraya.';

  @override
  String get termsUseTitle => 'Using Thuraya';

  @override
  String get termsUse =>
      'Thuraya helps you discover restaurants and cafés. You can explore the map, search listings and read reviews as a guest. Sign in to save favorites, publish reviews or manage your wheel.\n\nYou must have legal capacity to enter this agreement. If a guardian’s authorization is required, your legal guardian must approve and supervise your use of the service. We may request evidence of that authority when necessary.';

  @override
  String get termsAccountTitle => 'Your account';

  @override
  String get termsAccount =>
      'Use a Saudi mobile number you control and give accurate registration details. Keep your contact information up to date. Never share a sign-in code or a verification link. If you suspect someone else is using your account, contact us promptly.';

  @override
  String get termsChoiceTitle => 'Choosing a venue';

  @override
  String get termsChoice =>
      '“Choose a Restaurant” randomly selects from listings that match your filters. The wheel picks randomly from your active options. Neither makes a booking or places an order. A suggestion may repeat, and some filters may return no match.\n\nThe Thuraya Star is an editorial distinction. It is separate from our numerical evaluations and community ratings. Trending positions can change. None of these signals guarantees the quality, safety or availability of a venue.';

  @override
  String get termsReviewsTitle => 'Posting reviews and photos';

  @override
  String get termsReviews =>
      'You must agree to these terms before posting. Review a place only if you have firsthand experience of it. You may post one review per branch and include a comment and up to three photos. Your rating can affect the venue’s community score.\n\nYour account name, profile photo if available, rating, date and comment may become public after moderation. An admin checks every photo before publication. Photos may also appear in the venue’s gallery. Check the whole image before uploading it.';

  @override
  String get termsCommunityTitle => 'Community rules';

  @override
  String get termsCommunity =>
      'Be honest. Describe your own experience. Do not post fake reviews, accept rewards for a particular rating, coordinate ratings, impersonate anyone or review a business you own or work for. Disclose any personal or commercial connection that could influence your opinion.\n\nRespect others. You may criticize a meal or service. Do not threaten, harass, discriminate, promote hatred or violence, make knowingly false accusations, or post sexually explicit, exploitative or unlawful material. Content that harms or exploits children is prohibited.\n\nProtect privacy. Share only material you have the right to publish. Obtain permission from identifiable people or obscure them. Do not post private conversations, personal contact details, payment information or receipts showing identifying details.\n\nUse the service fairly. Do not send spam, advertise through reviews, manipulate rankings, harvest personal data, misuse verification codes, interfere with the service or evade account restrictions.';

  @override
  String get termsReportingTitle => 'Reporting a problem';

  @override
  String termsReporting(String email) {
    return 'Use the menu on a review or photo to report content or block the author. We may hide content during an investigation. You can also contact us without signing in.\n\nTo report a review, photo, account, rights violation or incorrect listing, email $email. Include the venue, a description of the item, the reason and any relevant evidence. Redact unrelated personal details. You do not need a Thuraya account to report a problem.';
  }

  @override
  String get termsContentTitle => 'Content rights';

  @override
  String get termsContent =>
      'You retain your rights in what you post. You grant thuraya.rd a non-exclusive, worldwide, royalty-free license to store, reproduce, resize and display that content to operate Thuraya. Providers working for us may use it only for those purposes. We may show a review photo in a venue gallery without presenting it as an official venue photo.\n\nThis license ends when we remove the content, except for copies we must retain by law. Others may already have copied public posts. Thuraya’s branding, software, editorial material and maps belong to their respective rights holders. Respect the licenses and attributions displayed in the service.';

  @override
  String get termsEnforcementTitle => 'Enforcement, appeals and leaving';

  @override
  String termsEnforcement(String email) {
    return 'We may review reports, remove content or restrict accounts to address violations, protect users or comply with the law. Serious risks may require immediate action. To ask us to reconsider, email us the decision and your reasons. We will review the context and reply where permitted.\n\nYou may stop using Thuraya at any time. You can delete your account in My details under Manage account. Email $email to request removal of your content or deletion of your account and associated data. We may verify account ownership. The Privacy Policy explains retention and your rights.';
  }

  @override
  String get termsVenuesTitle => 'Venues and outside services';

  @override
  String get termsVenues =>
      'Menus, prices, hours and map details may change. Confirm them with the venue, especially ingredients, allergens and dietary requirements. When you open an external menu or directions, the other service’s terms apply. Venues are responsible for their own offerings. We remain responsible for our obligations under applicable law.';

  @override
  String get termsChangesTitle => 'Changes and disputes';

  @override
  String get termsChanges =>
      'We will publish updated terms and notify you of material changes before they apply, obtaining renewed agreement where required. Saudi law governs these terms, subject to mandatory protections. You can contact us to resolve a concern or refer it to the competent authority or court. Nothing here limits rights or liability that the law does not allow us to exclude.';

  @override
  String get branchContacts => 'Contact this branch';

  @override
  String get branchHoursAndContacts => 'Hours and contact details';

  @override
  String get branchZoomIn =>
      'Zoom in or narrow your filters to see individual branches.';

  @override
  String get branchSelector => 'Choose a branch';

  @override
  String get branchUnavailable => 'Branch currently unavailable';

  @override
  String get branchHours => 'Opening hours';

  @override
  String get branchClosed => 'Closed';

  @override
  String get branchNextDay => 'next day';

  @override
  String branchCountLabel(int count) {
    return 'Branches · $count';
  }

  @override
  String get visitedThisBranch => 'Thuraya visited this branch.';

  @override
  String visitedOtherBranch(String name) {
    return 'Thuraya reviewed this restaurant at the $name branch.';
  }

  @override
  String get branchSun => 'Sunday';

  @override
  String get branchMon => 'Monday';

  @override
  String get branchTue => 'Tuesday';

  @override
  String get branchWed => 'Wednesday';

  @override
  String get branchThu => 'Thursday';

  @override
  String get branchFri => 'Friday';

  @override
  String get branchSat => 'Saturday';

  @override
  String get branchAllDay => 'Open 24 hours';

  @override
  String get branchContactError => 'Unable to open this contact method.';

  @override
  String branchDistance(String distance) {
    return '$distance km';
  }
}

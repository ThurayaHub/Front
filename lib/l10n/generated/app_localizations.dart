import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @discoveryClearQuery.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get discoveryClearQuery;

  /// No description provided for @discoveryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get discoveryRecent;

  /// No description provided for @discoveryRemoveRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove recent search'**
  String get discoveryRemoveRecent;

  /// No description provided for @discoveryExplore.
  ///
  /// In en, this message translates to:
  /// **'Find somewhere new'**
  String get discoveryExplore;

  /// No description provided for @discoveryHighlyRated.
  ///
  /// In en, this message translates to:
  /// **'Highly rated'**
  String get discoveryHighlyRated;

  /// No description provided for @discoveryBrowseArea.
  ///
  /// In en, this message translates to:
  /// **'Explore this map area'**
  String get discoveryBrowseArea;

  /// No description provided for @discoveryCuisines.
  ///
  /// In en, this message translates to:
  /// **'Explore by cuisine'**
  String get discoveryCuisines;

  /// No description provided for @discoveryCurrentArea.
  ///
  /// In en, this message translates to:
  /// **'Selected map area'**
  String get discoveryCurrentArea;

  /// No description provided for @discoveryCityScope.
  ///
  /// In en, this message translates to:
  /// **'Across {city}'**
  String discoveryCityScope(String city);

  /// No description provided for @discoveryCityAction.
  ///
  /// In en, this message translates to:
  /// **'Search all of {city}'**
  String discoveryCityAction(String city);

  /// No description provided for @discoverySearchArea.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get discoverySearchArea;

  /// No description provided for @discoveryMorePins.
  ///
  /// In en, this message translates to:
  /// **'Load more pins'**
  String get discoveryMorePins;

  /// No description provided for @discoveryLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more results'**
  String get discoveryLoadMore;

  /// No description provided for @discoveryMoreError.
  ///
  /// In en, this message translates to:
  /// **'More matches couldn’t be loaded.'**
  String get discoveryMoreError;

  /// No description provided for @discoveryError.
  ///
  /// In en, this message translates to:
  /// **'Search couldn’t load. Please try again.'**
  String get discoveryError;

  /// No description provided for @discoveryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No restaurants match this search.'**
  String get discoveryNoResults;

  /// No description provided for @discoveryNoFilteredResults.
  ///
  /// In en, this message translates to:
  /// **'No restaurants match these filters.'**
  String get discoveryNoFilteredResults;

  /// No description provided for @discoveryResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get discoveryResetFilters;

  /// No description provided for @discoveryBroadenArea.
  ///
  /// In en, this message translates to:
  /// **'Search the whole city'**
  String get discoveryBroadenArea;

  /// No description provided for @discoveryLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding restaurants'**
  String get discoveryLoading;

  /// No description provided for @discoveryLoadedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 result loaded} other{{count} results loaded}}'**
  String discoveryLoadedCount(int count);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Thuraya'**
  String get appTitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @trendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trendingTitle;

  /// No description provided for @trendingDescription.
  ///
  /// In en, this message translates to:
  /// **'Trending restaurants'**
  String get trendingDescription;

  /// No description provided for @trendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trending restaurants right now'**
  String get trendingEmpty;

  /// No description provided for @trendingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Trending restaurants cannot be loaded right now'**
  String get trendingLoadError;

  /// No description provided for @trendingRankLabel.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}'**
  String trendingRankLabel(int rank);

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get activeNow;

  /// No description provided for @trendingRestaurantOneName.
  ///
  /// In en, this message translates to:
  /// **'Ilia Diving'**
  String get trendingRestaurantOneName;

  /// No description provided for @trendingRestaurantOneDetails.
  ///
  /// In en, this message translates to:
  /// **'Seafood • Al Olaya'**
  String get trendingRestaurantOneDetails;

  /// No description provided for @trendingRestaurantTwoName.
  ///
  /// In en, this message translates to:
  /// **'Al Osool Roastery'**
  String get trendingRestaurantTwoName;

  /// No description provided for @trendingRestaurantTwoDetails.
  ///
  /// In en, this message translates to:
  /// **'Specialty coffee • Al Malqa'**
  String get trendingRestaurantTwoDetails;

  /// No description provided for @trendingRestaurantThreeName.
  ///
  /// In en, this message translates to:
  /// **'Locomotive'**
  String get trendingRestaurantThreeName;

  /// No description provided for @trendingRestaurantThreeDetails.
  ///
  /// In en, this message translates to:
  /// **'Fine desserts • Al Sulaymaniyah'**
  String get trendingRestaurantThreeDetails;

  /// No description provided for @restaurantOneCategory.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get restaurantOneCategory;

  /// No description provided for @restaurantOneNeighborhood.
  ///
  /// In en, this message translates to:
  /// **'Al Olaya'**
  String get restaurantOneNeighborhood;

  /// No description provided for @restaurantOneDescription.
  ///
  /// In en, this message translates to:
  /// **'Ilia Diving offers an exceptional seafood experience blending contemporary global flavors with classic coastal touches, in a refined atmosphere with attentive service for guests seeking something distinctive.'**
  String get restaurantOneDescription;

  /// No description provided for @restaurantTwoCategory.
  ///
  /// In en, this message translates to:
  /// **'Specialty coffee'**
  String get restaurantTwoCategory;

  /// No description provided for @restaurantTwoNeighborhood.
  ///
  /// In en, this message translates to:
  /// **'Al Malqa'**
  String get restaurantTwoNeighborhood;

  /// No description provided for @restaurantTwoDescription.
  ///
  /// In en, this message translates to:
  /// **'Al Osool Roastery offers a specialty coffee experience with close attention to every detail, from selecting and roasting the beans to serving them in a calm, modern setting for coffee lovers.'**
  String get restaurantTwoDescription;

  /// No description provided for @restaurantThreeCategory.
  ///
  /// In en, this message translates to:
  /// **'Fine desserts'**
  String get restaurantThreeCategory;

  /// No description provided for @restaurantThreeNeighborhood.
  ///
  /// In en, this message translates to:
  /// **'Al Sulaymaniyah'**
  String get restaurantThreeNeighborhood;

  /// No description provided for @restaurantThreeDescription.
  ///
  /// In en, this message translates to:
  /// **'Locomotive presents an inventive selection of carefully prepared fine desserts, with balanced flavors and elegant presentation in a warm setting for memorable gatherings.'**
  String get restaurantThreeDescription;

  /// No description provided for @saveRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Save restaurant'**
  String get saveRestaurant;

  /// No description provided for @thurayaStar.
  ///
  /// In en, this message translates to:
  /// **'Thuraya Star'**
  String get thurayaStar;

  /// No description provided for @thurayaStarDescription.
  ///
  /// In en, this message translates to:
  /// **'Awarded the star of excellence for culinary creativity'**
  String get thurayaStarDescription;

  /// No description provided for @thurayaRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Thuraya rating'**
  String get thurayaRatingLabel;

  /// No description provided for @thurayaReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Thuraya review'**
  String get thurayaReviewLabel;

  /// No description provided for @thurayaEvaluations.
  ///
  /// In en, this message translates to:
  /// **'Thuraya evaluations'**
  String get thurayaEvaluations;

  /// No description provided for @thurayaRatedOn.
  ///
  /// In en, this message translates to:
  /// **'Rated on {date}'**
  String thurayaRatedOn(String date);

  /// No description provided for @thurayaRatingUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated on {date}'**
  String thurayaRatingUpdatedOn(String date);

  /// No description provided for @userReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} user reviews'**
  String userReviewCount(int count);

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @directionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Directions cannot be opened right now.'**
  String get directionsUnavailable;

  /// No description provided for @shareUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This restaurant cannot be shared right now.'**
  String get shareUnavailable;

  /// No description provided for @aboutRestaurant.
  ///
  /// In en, this message translates to:
  /// **'About the restaurant'**
  String get aboutRestaurant;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @overviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTab;

  /// No description provided for @detailsThurayaTab.
  ///
  /// In en, this message translates to:
  /// **'Thuraya Review'**
  String get detailsThurayaTab;

  /// No description provided for @detailsMenuTab.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get detailsMenuTab;

  /// No description provided for @detailsViewAllPhotos.
  ///
  /// In en, this message translates to:
  /// **'View all photos'**
  String get detailsViewAllPhotos;

  /// No description provided for @detailsWhatWeTried.
  ///
  /// In en, this message translates to:
  /// **'What We Tried'**
  String get detailsWhatWeTried;

  /// No description provided for @detailsThurayaRating.
  ///
  /// In en, this message translates to:
  /// **'Thuraya Rating'**
  String get detailsThurayaRating;

  /// No description provided for @detailsThurayaAverage.
  ///
  /// In en, this message translates to:
  /// **'Overall average'**
  String get detailsThurayaAverage;

  /// No description provided for @detailsTaste.
  ///
  /// In en, this message translates to:
  /// **'Taste'**
  String get detailsTaste;

  /// No description provided for @detailsQualityForPrice.
  ///
  /// In en, this message translates to:
  /// **'Food Quality for Price'**
  String get detailsQualityForPrice;

  /// No description provided for @detailsAtmosphere.
  ///
  /// In en, this message translates to:
  /// **'Atmosphere'**
  String get detailsAtmosphere;

  /// No description provided for @detailsService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get detailsService;

  /// No description provided for @detailsPastThurayaReviews.
  ///
  /// In en, this message translates to:
  /// **'Past Thuraya reviews'**
  String get detailsPastThurayaReviews;

  /// No description provided for @detailsOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open digital menu'**
  String get detailsOpenMenu;

  /// No description provided for @detailsNoMenu.
  ///
  /// In en, this message translates to:
  /// **'This restaurant hasn’t shared a menu yet.'**
  String get detailsNoMenu;

  /// No description provided for @detailsMenuUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The menu link couldn’t be opened.'**
  String get detailsMenuUnavailable;

  /// No description provided for @reviewAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos (optional)'**
  String get reviewAddPhotos;

  /// No description provided for @reviewRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get reviewRemovePhoto;

  /// No description provided for @reviewPhotoPickerError.
  ///
  /// In en, this message translates to:
  /// **'Photos couldn’t be opened. Please try again.'**
  String get reviewPhotoPickerError;

  /// No description provided for @reviewPhotoSizeError.
  ///
  /// In en, this message translates to:
  /// **'Choose up to three photos, 5 MB each.'**
  String get reviewPhotoSizeError;

  /// No description provided for @detailsNoThurayaEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Thuraya hasn’t reviewed this restaurant yet.'**
  String get detailsNoThurayaEvaluation;

  /// No description provided for @detailsNoThurayaHint.
  ///
  /// In en, this message translates to:
  /// **'Once we do, you’ll find the dishes we tried and our ratings here.'**
  String get detailsNoThurayaHint;

  /// No description provided for @detailsAwardExplanation.
  ///
  /// In en, this message translates to:
  /// **'A distinction awarded by Thuraya to selected restaurants.'**
  String get detailsAwardExplanation;

  /// No description provided for @detailsOptionalComment.
  ///
  /// In en, this message translates to:
  /// **'Your comment (optional)'**
  String get detailsOptionalComment;

  /// No description provided for @detailsPreviousPhoto.
  ///
  /// In en, this message translates to:
  /// **'Previous photo'**
  String get detailsPreviousPhoto;

  /// No description provided for @detailsNextPhoto.
  ///
  /// In en, this message translates to:
  /// **'Next photo'**
  String get detailsNextPhoto;

  /// No description provided for @detailsRatingValue.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5'**
  String detailsRatingValue(String rating);

  /// No description provided for @detailsEmptyOverview.
  ///
  /// In en, this message translates to:
  /// **'More details will appear here as they become available.'**
  String get detailsEmptyOverview;

  /// No description provided for @detailsRatingBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Rating breakdown'**
  String get detailsRatingBreakdown;

  /// No description provided for @detailsReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 review} other{{count} reviews}}'**
  String detailsReviewCount(int count);

  /// No description provided for @detailsRatingBreakdownValue.
  ///
  /// In en, this message translates to:
  /// **'Rating {rating} out of 5, {count, plural, one{1 review} other{{count} reviews}}'**
  String detailsRatingBreakdownValue(int rating, int count);

  /// No description provided for @communityRating.
  ///
  /// In en, this message translates to:
  /// **'Community rating'**
  String get communityRating;

  /// No description provided for @restaurantHighlights.
  ///
  /// In en, this message translates to:
  /// **'Restaurant highlights'**
  String get restaurantHighlights;

  /// No description provided for @restaurantInformation.
  ///
  /// In en, this message translates to:
  /// **'Restaurant information'**
  String get restaurantInformation;

  /// No description provided for @restaurantLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get restaurantLocation;

  /// No description provided for @cuisines.
  ///
  /// In en, this message translates to:
  /// **'Cuisines'**
  String get cuisines;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @outOfFive.
  ///
  /// In en, this message translates to:
  /// **'out of 5'**
  String get outOfFive;

  /// No description provided for @outOfTen.
  ///
  /// In en, this message translates to:
  /// **'out of 10'**
  String get outOfTen;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @noPhotosAvailable.
  ///
  /// In en, this message translates to:
  /// **'No restaurant photos yet'**
  String get noPhotosAvailable;

  /// No description provided for @noPhotosAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos will appear here when they become available.'**
  String get noPhotosAvailableSubtitle;

  /// No description provided for @thurayaStarMeaning.
  ///
  /// In en, this message translates to:
  /// **'What is the Thuraya Star?'**
  String get thurayaStarMeaning;

  /// No description provided for @thurayaStarMeaningDescription.
  ///
  /// In en, this message translates to:
  /// **'The Thuraya Star is an exclusive distinction awarded by Thuraya. It is separate from Thuraya\'s numerical evaluation and community ratings.'**
  String get thurayaStarMeaningDescription;

  /// No description provided for @photoPosition.
  ///
  /// In en, this message translates to:
  /// **'Photo {current} of {total}'**
  String photoPosition(int current, int total);

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @openRestaurantReviews.
  ///
  /// In en, this message translates to:
  /// **'View user reviews'**
  String get openRestaurantReviews;

  /// No description provided for @ratingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String ratingCount(int count);

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @loadingReviews.
  ///
  /// In en, this message translates to:
  /// **'Loading reviews...'**
  String get loadingReviews;

  /// No description provided for @reviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Reviews could not be loaded.'**
  String get reviewsLoadError;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a restaurant or café'**
  String get homeSearchHint;

  /// No description provided for @homeAwardOnly.
  ///
  /// In en, this message translates to:
  /// **'Thuraya Star only'**
  String get homeAwardOnly;

  /// No description provided for @homeAwardHint.
  ///
  /// In en, this message translates to:
  /// **'Awarded by Thuraya'**
  String get homeAwardHint;

  /// No description provided for @homeShowResultsCount.
  ///
  /// In en, this message translates to:
  /// **'Show results ({count})'**
  String homeShowResultsCount(int count);

  /// No description provided for @homeCategoryChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get homeCategoryChinese;

  /// No description provided for @homeCategoryAsian.
  ///
  /// In en, this message translates to:
  /// **'Asian'**
  String get homeCategoryAsian;

  /// No description provided for @homeCategorySaudi.
  ///
  /// In en, this message translates to:
  /// **'Saudi'**
  String get homeCategorySaudi;

  /// No description provided for @homeCategoryGulf.
  ///
  /// In en, this message translates to:
  /// **'Gulf'**
  String get homeCategoryGulf;

  /// No description provided for @homeCategoryAmerican.
  ///
  /// In en, this message translates to:
  /// **'American'**
  String get homeCategoryAmerican;

  /// No description provided for @homeCategoryItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get homeCategoryItalian;

  /// No description provided for @homeCategoryIndian.
  ///
  /// In en, this message translates to:
  /// **'Indian'**
  String get homeCategoryIndian;

  /// No description provided for @homeCategoryJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get homeCategoryJapanese;

  /// No description provided for @homeCategoryCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get homeCategoryCafe;

  /// No description provided for @homeCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get homeCategoryOther;

  /// No description provided for @homePriceBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get homePriceBudget;

  /// No description provided for @homePriceModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get homePriceModerate;

  /// No description provided for @homePriceUpscale.
  ///
  /// In en, this message translates to:
  /// **'Upscale'**
  String get homePriceUpscale;

  /// No description provided for @homePricePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get homePricePremium;

  /// No description provided for @homeViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get homeViewDetails;

  /// No description provided for @homeRestaurantType.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get homeRestaurantType;

  /// No description provided for @homeMinimumRatingOption.
  ///
  /// In en, this message translates to:
  /// **'At least {rating} out of 5'**
  String homeMinimumRatingOption(int rating);

  /// No description provided for @searchRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Search for a restaurant...'**
  String get searchRestaurant;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @filterRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Filter restaurants'**
  String get filterRestaurants;

  /// No description provided for @searchFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFiltersTitle;

  /// No description provided for @homeFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get homeFilterReset;

  /// No description provided for @priceFilter.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceFilter;

  /// No description provided for @categoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Cuisine and categories'**
  String get categoryFilter;

  /// No description provided for @ratingFilter.
  ///
  /// In en, this message translates to:
  /// **'Minimum user rating'**
  String get ratingFilter;

  /// No description provided for @minimumRatingHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minimumRatingHint;

  /// No description provided for @hasThurayaRatingFilter.
  ///
  /// In en, this message translates to:
  /// **'Thuraya evaluations'**
  String get hasThurayaRatingFilter;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResults;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @restaurantResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 restaurant} other{{count} restaurants}}'**
  String restaurantResultsCount(int count);

  /// No description provided for @noSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find matching restaurants'**
  String get noSearchResultsTitle;

  /// No description provided for @noSearchResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or removing some filters'**
  String get noSearchResultsSubtitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @searchResultsError.
  ///
  /// In en, this message translates to:
  /// **'Search results could not be loaded'**
  String get searchResultsError;

  /// No description provided for @filterOptionsError.
  ///
  /// In en, this message translates to:
  /// **'Filter choices could not be loaded'**
  String get filterOptionsError;

  /// No description provided for @activeFilters.
  ///
  /// In en, this message translates to:
  /// **'Active filters'**
  String get activeFilters;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @locatingCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Finding your current location'**
  String get locatingCurrentLocation;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is blocked. You can enable it in Settings.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off'**
  String get locationServicesDisabled;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location right now. Please try again.'**
  String get locationUnavailable;

  /// No description provided for @restaurantMarkersUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Restaurants cannot be loaded on the map right now'**
  String get restaurantMarkersUnavailable;

  /// No description provided for @loadingRestaurantDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading restaurant details...'**
  String get loadingRestaurantDetails;

  /// No description provided for @restaurantDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Restaurant details cannot be loaded right now'**
  String get restaurantDetailsUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @serviceAvailableInRegion.
  ///
  /// In en, this message translates to:
  /// **'The service is currently available only in {region}'**
  String serviceAvailableInRegion(String region);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @homeRestaurantName.
  ///
  /// In en, this message translates to:
  /// **'Nozomi'**
  String get homeRestaurantName;

  /// No description provided for @homeRestaurantCategory.
  ///
  /// In en, this message translates to:
  /// **'Contemporary Japanese cuisine'**
  String get homeRestaurantCategory;

  /// No description provided for @homeRestaurantNeighborhood.
  ///
  /// In en, this message translates to:
  /// **'Al Olaya'**
  String get homeRestaurantNeighborhood;

  /// No description provided for @homeRestaurantDescription.
  ///
  /// In en, this message translates to:
  /// **'Nozomi offers a refined contemporary Japanese dining experience with elegant dishes, balanced flavors, and attentive service in a sophisticated atmosphere.'**
  String get homeRestaurantDescription;

  /// No description provided for @minutesAway.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesAway(int count);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @trending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// No description provided for @wheel.
  ///
  /// In en, this message translates to:
  /// **'Wheel'**
  String get wheel;

  /// No description provided for @wheelHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Leave it to us'**
  String get wheelHeroTitle;

  /// No description provided for @wheelHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel and try your luck'**
  String get wheelHeroSubtitle;

  /// No description provided for @addWheelOption.
  ///
  /// In en, this message translates to:
  /// **'Add an option'**
  String get addWheelOption;

  /// No description provided for @enterWheelOption.
  ///
  /// In en, this message translates to:
  /// **'Enter an option name'**
  String get enterWheelOption;

  /// No description provided for @duplicateWheelOption.
  ///
  /// In en, this message translates to:
  /// **'This option already exists'**
  String get duplicateWheelOption;

  /// No description provided for @minimumWheelOptions.
  ///
  /// In en, this message translates to:
  /// **'Add at least two options'**
  String get minimumWheelOptions;

  /// No description provided for @spinWheel.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel'**
  String get spinWheel;

  /// No description provided for @yourWheelChoice.
  ///
  /// In en, this message translates to:
  /// **'Your choice is'**
  String get yourWheelChoice;

  /// No description provided for @wheelSpinAgain.
  ///
  /// In en, this message translates to:
  /// **'Spin again'**
  String get wheelSpinAgain;

  /// No description provided for @wheelDismissResult.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wheelDismissResult;

  /// No description provided for @wheelEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Add your options and start spinning'**
  String get wheelEmptyState;

  /// No description provided for @removeWheelOption.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get removeWheelOption;

  /// No description provided for @wheelNetworkError.
  ///
  /// In en, this message translates to:
  /// **'The wheel could not connect right now. Please try again.'**
  String get wheelNetworkError;

  /// No description provided for @wheelBadRequestError.
  ///
  /// In en, this message translates to:
  /// **'The wheel request could not be completed. Check the options and try again.'**
  String get wheelBadRequestError;

  /// No description provided for @wheelForbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this wheel session.'**
  String get wheelForbiddenError;

  /// No description provided for @wheelNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'This wheel session is no longer available. Please try again.'**
  String get wheelNotFoundError;

  /// No description provided for @wheelInvalidResponseError.
  ///
  /// In en, this message translates to:
  /// **'The wheel returned an unexpected result. Please try again.'**
  String get wheelInvalidResponseError;

  /// No description provided for @chooseRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Choose a restaurant'**
  String get chooseRestaurant;

  /// No description provided for @chooseRestaurantNavigation.
  ///
  /// In en, this message translates to:
  /// **'Pick for me'**
  String get chooseRestaurantNavigation;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @authenticationWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Thuraya'**
  String get authenticationWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to continue to Thuraya features that require an account.'**
  String get loginSubtitle;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneNumber;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'05XXXXXXXX'**
  String get phoneNumberHint;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify mobile number'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the one-time code sent to your mobile number.'**
  String get otpSubtitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to {phoneNumber}'**
  String otpSentTo(String phoneNumber);

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCode;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpHint;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendOtp;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'A new verification code was sent.'**
  String get otpSent;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid verification code'**
  String get invalidOtp;

  /// No description provided for @otpTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get otpTooManyRequests;

  /// No description provided for @otpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone verification is unavailable right now. Please try again.'**
  String get otpUnavailable;

  /// No description provided for @registrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete registration'**
  String get registrationTitle;

  /// No description provided for @registrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This number is not registered. Complete your details to create a Thuraya account.'**
  String get registrationSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fullName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @changePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get changePhoneNumber;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidSaudiPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Saudi mobile number starting with 05'**
  String get invalidSaudiPhone;

  /// No description provided for @invalidNameCharacters.
  ///
  /// In en, this message translates to:
  /// **'Name can contain only Arabic or English letters and spaces'**
  String get invalidNameCharacters;

  /// No description provided for @invalidEmailCharacters.
  ///
  /// In en, this message translates to:
  /// **'Email contains invalid characters'**
  String get invalidEmailCharacters;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use'**
  String get emailAlreadyInUse;

  /// No description provided for @maximumLengthExceeded.
  ///
  /// In en, this message translates to:
  /// **'Maximum length is {maxLength} characters'**
  String maximumLengthExceeded(int maxLength);

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @authenticationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete login right now. Please try again.'**
  String get authenticationUnavailable;

  /// No description provided for @accountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Thuraya'**
  String get accountGuestTitle;

  /// No description provided for @accountGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to use favorites and features linked to your account.'**
  String get accountGuestSubtitle;

  /// No description provided for @accountWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String accountWelcome(String name);

  /// No description provided for @accountAuthenticatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your session is stored securely and protected Thuraya features are available.'**
  String get accountAuthenticatedSubtitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out...'**
  String get loggingOut;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @favoriteUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Favorites cannot be updated right now. Please try again.'**
  String get favoriteUpdateUnavailable;

  /// No description provided for @profileDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'My details'**
  String get profileDetailsTitle;

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My favorites'**
  String get myFavorites;

  /// No description provided for @myReviews.
  ///
  /// In en, this message translates to:
  /// **'My reviews'**
  String get myReviews;

  /// No description provided for @emailVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get emailVerified;

  /// No description provided for @emailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not Verified'**
  String get emailUnverified;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmail;

  /// No description provided for @resendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get resendVerificationEmail;

  /// No description provided for @resendVerificationEmailIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendVerificationEmailIn(int seconds);

  /// No description provided for @sendingVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Sending verification email...'**
  String get sendingVerificationEmail;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Open the link in the email, then return to Thuraya.'**
  String get verificationEmailSent;

  /// No description provided for @verificationEmailRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Please wait before requesting another verification email.'**
  String get verificationEmailRateLimited;

  /// No description provided for @verificationEmailRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the verification email. Please try again.'**
  String get verificationEmailRequestFailed;

  /// No description provided for @reviewsWritten.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsWritten(int count);

  /// No description provided for @profileDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Thuraya account information'**
  String get profileDetailsSubtitle;

  /// No description provided for @favoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurants you\'ve saved for easy access'**
  String get favoritesSubtitle;

  /// No description provided for @myReviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant opinions and experiences'**
  String get myReviewsSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailVerificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Email verification'**
  String get emailVerificationLabel;

  /// No description provided for @notAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get notAdded;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {year}'**
  String memberSince(int year);

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Data could not be loaded'**
  String get profileLoadError;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any favorite restaurants yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save restaurants you like and find them here'**
  String get favoritesEmptySubtitle;

  /// No description provided for @reviewsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t written any reviews yet'**
  String get reviewsEmptyTitle;

  /// No description provided for @reviewsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a restaurant and share your experience'**
  String get reviewsEmptySubtitle;

  /// No description provided for @exploreRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Explore restaurants'**
  String get exploreRestaurants;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @favoriteRemoveError.
  ///
  /// In en, this message translates to:
  /// **'The restaurant could not be removed from favorites'**
  String get favoriteRemoveError;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @chooseStepOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get chooseStepOf;

  /// No description provided for @choosePriceTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your budget?'**
  String get choosePriceTitle;

  /// No description provided for @choosePriceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the price level that suits you'**
  String get choosePriceSubtitle;

  /// No description provided for @chooseCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you craving today?'**
  String get chooseCategoryTitle;

  /// No description provided for @chooseCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more cuisines, or choose All'**
  String get chooseCategorySubtitle;

  /// No description provided for @allCuisines.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCuisines;

  /// No description provided for @chooseNeighborhoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Where would you like to eat?'**
  String get chooseNeighborhoodTitle;

  /// No description provided for @chooseNeighborhoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a suitable neighborhood or neighborhoods'**
  String get chooseNeighborhoodSubtitle;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @selectionRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one option to continue'**
  String get selectionRequired;

  /// No description provided for @searchNeighborhood.
  ///
  /// In en, this message translates to:
  /// **'Search for a neighborhood...'**
  String get searchNeighborhood;

  /// No description provided for @selectedNeighborhoods.
  ///
  /// In en, this message translates to:
  /// **'Selected neighborhoods'**
  String get selectedNeighborhoods;

  /// No description provided for @allNeighborhoods.
  ///
  /// In en, this message translates to:
  /// **'All neighborhoods'**
  String get allNeighborhoods;

  /// No description provided for @allNeighborhoodsHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it open and we\'ll search every neighborhood'**
  String get allNeighborhoodsHint;

  /// No description provided for @noNeighborhoodResults.
  ///
  /// In en, this message translates to:
  /// **'No neighborhood matches that search'**
  String get noNeighborhoodResults;

  /// No description provided for @chooseLoading.
  ///
  /// In en, this message translates to:
  /// **'One moment... Thuraya is choosing for you'**
  String get chooseLoading;

  /// No description provided for @recommendationTitle.
  ///
  /// In en, this message translates to:
  /// **'Thuraya\'s choice for you'**
  String get recommendationTitle;

  /// No description provided for @viewRestaurant.
  ///
  /// In en, this message translates to:
  /// **'View restaurant'**
  String get viewRestaurant;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another restaurant'**
  String get chooseAnother;

  /// No description provided for @changeSelections.
  ///
  /// In en, this message translates to:
  /// **'Change selections'**
  String get changeSelections;

  /// No description provided for @noMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a restaurant matching every choice'**
  String get noMatchTitle;

  /// No description provided for @noMatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broaden your choices and we\'ll choose again'**
  String get noMatchSubtitle;

  /// No description provided for @editSelections.
  ///
  /// In en, this message translates to:
  /// **'Edit selections'**
  String get editSelections;

  /// No description provided for @chooseLookupError.
  ///
  /// In en, this message translates to:
  /// **'Restaurant choices cannot be loaded right now'**
  String get chooseLookupError;

  /// No description provided for @chooseRequestError.
  ///
  /// In en, this message translates to:
  /// **'A restaurant cannot be selected right now. Try again.'**
  String get chooseRequestError;

  /// No description provided for @recommendedRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedRestaurant;

  /// No description provided for @writeYourReview.
  ///
  /// In en, this message translates to:
  /// **'Write your review'**
  String get writeYourReview;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @reviewRatingBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get reviewRatingBad;

  /// No description provided for @reviewRatingAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get reviewRatingAcceptable;

  /// No description provided for @reviewRatingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewRatingGood;

  /// No description provided for @reviewRatingVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get reviewRatingVeryGood;

  /// No description provided for @reviewRatingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reviewRatingExcellent;

  /// No description provided for @reviewCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Your comment'**
  String get reviewCommentLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your experience with the restaurant...'**
  String get reviewCommentHint;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @reviewCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your review was added successfully'**
  String get reviewCreatedSuccess;

  /// No description provided for @reviewSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Your review could not be submitted right now. Please try again.'**
  String get reviewSubmitError;

  /// No description provided for @reviewDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'You have already reviewed this restaurant.'**
  String get reviewDuplicateError;

  /// No description provided for @editProfileField.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editProfileField;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get unverified;

  /// No description provided for @editNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editNameTitle;

  /// No description provided for @editEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Change email address'**
  String get editEmailTitle;

  /// No description provided for @editPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get editPhoneTitle;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameRequired;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your profile was updated.'**
  String get profileUpdateSuccess;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t update your profile. Please try again.'**
  String get profileUpdateFailed;

  /// No description provided for @pendingEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email change pending'**
  String get pendingEmailTitle;

  /// No description provided for @pendingEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Your current email remains active until you confirm it.'**
  String pendingEmailMessage(String email);

  /// No description provided for @pendingPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile change pending'**
  String get pendingPhoneTitle;

  /// No description provided for @pendingPhoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP sent to {phone} to finish changing your mobile number.'**
  String pendingPhoneMessage(String phone);

  /// No description provided for @enterOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify new mobile number'**
  String get enterOtpTitle;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @cancelChange.
  ///
  /// In en, this message translates to:
  /// **'Cancel change'**
  String get cancelChange;

  /// No description provided for @emailChangeRequested.
  ///
  /// In en, this message translates to:
  /// **'Check the new inbox and open the verification link.'**
  String get emailChangeRequested;

  /// No description provided for @phoneCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to the new mobile number.'**
  String get phoneCodeSent;

  /// No description provided for @phoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number was changed and verified.'**
  String get phoneVerified;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @phase4WheelTitle.
  ///
  /// In en, this message translates to:
  /// **'Decide with a spin'**
  String get phase4WheelTitle;

  /// No description provided for @phase4WheelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Put your favorites on the wheel.'**
  String get phase4WheelSubtitle;

  /// No description provided for @phase4ManageOptions.
  ///
  /// In en, this message translates to:
  /// **'Manage options'**
  String get phase4ManageOptions;

  /// No description provided for @phase4WheelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading saved options'**
  String get phase4WheelLoading;

  /// No description provided for @phase4WheelSpinning.
  ///
  /// In en, this message translates to:
  /// **'Spinning…'**
  String get phase4WheelSpinning;

  /// No description provided for @phase4WheelEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add two options to take your first spin.'**
  String get phase4WheelEmpty;

  /// No description provided for @phase4WheelNumbered.
  ///
  /// In en, this message translates to:
  /// **'Find the full names in Manage options.'**
  String get phase4WheelNumbered;

  /// No description provided for @phase4WheelManyOptions.
  ///
  /// In en, this message translates to:
  /// **'Open Manage options to see the full list.'**
  String get phase4WheelManyOptions;

  /// No description provided for @phase4RemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this option?'**
  String get phase4RemoveTitle;

  /// No description provided for @phase4OptionName.
  ///
  /// In en, this message translates to:
  /// **'Option name'**
  String get phase4OptionName;

  /// No description provided for @phase4SavedOptions.
  ///
  /// In en, this message translates to:
  /// **'Saved options'**
  String get phase4SavedOptions;

  /// No description provided for @phase4PickerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading preferences'**
  String get phase4PickerLoading;

  /// No description provided for @phase4PickerIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick any preferences, or leave it open and we’ll choose for you.'**
  String get phase4PickerIntro;

  /// No description provided for @phase4PickerSelecting.
  ///
  /// In en, this message translates to:
  /// **'Finding a restaurant…'**
  String get phase4PickerSelecting;

  /// No description provided for @phase4ResetPreferences.
  ///
  /// In en, this message translates to:
  /// **'Reset preferences'**
  String get phase4ResetPreferences;

  /// No description provided for @phase4Neighborhoods.
  ///
  /// In en, this message translates to:
  /// **'Neighborhoods'**
  String get phase4Neighborhoods;

  /// No description provided for @phase4ViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View restaurant details'**
  String get phase4ViewDetails;

  /// No description provided for @phase4ChooseAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose again'**
  String get phase4ChooseAgain;

  /// No description provided for @accountLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountLanguage;

  /// No description provided for @accountLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get accountLanguageEnglish;

  /// No description provided for @accountLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get accountLanguageArabic;

  /// No description provided for @languageSaveError.
  ///
  /// In en, this message translates to:
  /// **'Language changed for this visit. Tap again to save it on this device.'**
  String get languageSaveError;

  /// No description provided for @accountTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get accountTheme;

  /// No description provided for @accountThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get accountThemeLight;

  /// No description provided for @accountThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get accountThemeDark;

  /// No description provided for @accountThemeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get accountThemeAutomatic;

  /// No description provided for @themeSaveError.
  ///
  /// In en, this message translates to:
  /// **'Theme changed for this visit. Tap again to save it on this device.'**
  String get themeSaveError;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get accountEmailVerified;

  /// No description provided for @accountEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email awaiting verification'**
  String get accountEmailUnverified;

  /// No description provided for @accountLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Thuraya?'**
  String get accountLogoutTitle;

  /// No description provided for @accountLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved restaurants and reviews will be here when you sign back in.'**
  String get accountLogoutBody;

  /// No description provided for @profileContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get profileContactsTitle;

  /// No description provided for @profileEmailSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get profileEmailSheetTitle;

  /// No description provided for @profileEmailSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Open the verification link sent to this address. Your current email stays active until you confirm the new one.'**
  String get profileEmailSheetHint;

  /// No description provided for @profileCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check verification'**
  String get profileCheckEmail;

  /// No description provided for @profileEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'We haven’t received confirmation yet. If the link expired or was used, request a new link.'**
  String get profileEmailNotConfirmed;

  /// No description provided for @profileEmailLinkExpired.
  ///
  /// In en, this message translates to:
  /// **'This link has expired. Request a new one to continue.'**
  String get profileEmailLinkExpired;

  /// No description provided for @profileSendEmailLink.
  ///
  /// In en, this message translates to:
  /// **'Send verification link'**
  String get profileSendEmailLink;

  /// No description provided for @profileSendPhoneCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get profileSendPhoneCode;

  /// No description provided for @profilePhoneSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your new mobile number'**
  String get profilePhoneSheetTitle;

  /// No description provided for @profilePhoneSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to this number. Your current number stays active until verification succeeds.'**
  String get profilePhoneSheetHint;

  /// No description provided for @profilePhoneCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Check it and try again.'**
  String get profilePhoneCodeInvalid;

  /// No description provided for @profilePhoneCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new code.'**
  String get profilePhoneCodeExpired;

  /// No description provided for @profileContactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t start verification. Check the contact details and try again.'**
  String get profileContactUnavailable;

  /// No description provided for @profileContactInUse.
  ///
  /// In en, this message translates to:
  /// **'That contact detail is already in use.'**
  String get profileContactInUse;

  /// No description provided for @profileSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get profileSaving;

  /// No description provided for @profileVerifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerifiedStatus;

  /// No description provided for @profileNeedsVerification.
  ///
  /// In en, this message translates to:
  /// **'Needs verification'**
  String get profileNeedsVerification;

  /// No description provided for @profileFavoriteRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove saved restaurant?'**
  String get profileFavoriteRemoveTitle;

  /// No description provided for @profileRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get profileRemoveFavorite;

  /// No description provided for @profilePhoneResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String profilePhoneResendIn(int seconds);

  /// No description provided for @profileEditReview.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get profileEditReview;

  /// No description provided for @profileReviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your review was updated.'**
  String get profileReviewUpdated;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

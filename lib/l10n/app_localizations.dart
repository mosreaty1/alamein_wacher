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
/// import 'l10n/app_localizations.dart';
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

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Alamein Laundry'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Wash. Iron. Delivered to your door.'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get navNewOrder;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get homeGreeting;

  /// No description provided for @homeWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Fresh, clean clothes without leaving home.'**
  String get homeWelcomeMessage;

  /// No description provided for @homeStartOrder.
  ///
  /// In en, this message translates to:
  /// **'Start New Order'**
  String get homeStartOrder;

  /// No description provided for @homeOurServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get homeOurServices;

  /// No description provided for @serviceWashTitle.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get serviceWashTitle;

  /// No description provided for @serviceWashDesc.
  ///
  /// In en, this message translates to:
  /// **'Deep cleaning for all fabric types'**
  String get serviceWashDesc;

  /// No description provided for @serviceIronTitle.
  ///
  /// In en, this message translates to:
  /// **'Ironing'**
  String get serviceIronTitle;

  /// No description provided for @serviceIronDesc.
  ///
  /// In en, this message translates to:
  /// **'Crisp, wrinkle-free finish'**
  String get serviceIronDesc;

  /// No description provided for @serviceWashIronTitle.
  ///
  /// In en, this message translates to:
  /// **'Wash & Iron'**
  String get serviceWashIronTitle;

  /// No description provided for @serviceWashIronDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete care in one order'**
  String get serviceWashIronDesc;

  /// No description provided for @serviceDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup & Delivery'**
  String get serviceDeliveryTitle;

  /// No description provided for @serviceDeliveryDesc.
  ///
  /// In en, this message translates to:
  /// **'We come to you, both ways'**
  String get serviceDeliveryDesc;

  /// No description provided for @homeHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How It Works'**
  String get homeHowItWorks;

  /// No description provided for @howItWorksStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Schedule a Pickup'**
  String get howItWorksStep1Title;

  /// No description provided for @howItWorksStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Choose your clothes and pickup time'**
  String get howItWorksStep1Desc;

  /// No description provided for @howItWorksStep2Title.
  ///
  /// In en, this message translates to:
  /// **'We Wash & Iron'**
  String get howItWorksStep2Title;

  /// No description provided for @howItWorksStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Handled with care by our team'**
  String get howItWorksStep2Desc;

  /// No description provided for @howItWorksStep3Title.
  ///
  /// In en, this message translates to:
  /// **'We Deliver'**
  String get howItWorksStep3Title;

  /// No description provided for @howItWorksStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Fresh clothes back at your door'**
  String get howItWorksStep3Desc;

  /// No description provided for @selectItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Clothes'**
  String get selectItemsTitle;

  /// No description provided for @selectItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose items, quantities, and ironing'**
  String get selectItemsSubtitle;

  /// No description provided for @itemShirt.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get itemShirt;

  /// No description provided for @itemTShirt.
  ///
  /// In en, this message translates to:
  /// **'T-Shirt'**
  String get itemTShirt;

  /// No description provided for @itemPants.
  ///
  /// In en, this message translates to:
  /// **'Pants / Trousers'**
  String get itemPants;

  /// No description provided for @itemDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get itemDress;

  /// No description provided for @itemThobeAbaya.
  ///
  /// In en, this message translates to:
  /// **'Thobe / Abaya'**
  String get itemThobeAbaya;

  /// No description provided for @itemJacket.
  ///
  /// In en, this message translates to:
  /// **'Jacket / Coat'**
  String get itemJacket;

  /// No description provided for @itemBedsheet.
  ///
  /// In en, this message translates to:
  /// **'Bedsheet'**
  String get itemBedsheet;

  /// No description provided for @itemTowel.
  ///
  /// In en, this message translates to:
  /// **'Towel'**
  String get itemTowel;

  /// No description provided for @itemSuit.
  ///
  /// In en, this message translates to:
  /// **'Suit (2-piece)'**
  String get itemSuit;

  /// No description provided for @itemBlanket.
  ///
  /// In en, this message translates to:
  /// **'Blanket'**
  String get itemBlanket;

  /// No description provided for @itemOther.
  ///
  /// In en, this message translates to:
  /// **'Other Item'**
  String get itemOther;

  /// No description provided for @addIroning.
  ///
  /// In en, this message translates to:
  /// **'Add ironing'**
  String get addIroning;

  /// No description provided for @washPrice.
  ///
  /// In en, this message translates to:
  /// **'Wash'**
  String get washPrice;

  /// No description provided for @ironPrice.
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get ironPrice;

  /// No description provided for @perItem.
  ///
  /// In en, this message translates to:
  /// **'/ item'**
  String get perItem;

  /// No description provided for @itemsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items selected} =1{1 item selected} other{{count} items selected}}'**
  String itemsSelected(num count);

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @noItemsSelectedError.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one item to continue'**
  String get noItemsSelectedError;

  /// No description provided for @pickupDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Details'**
  String get pickupDetailsTitle;

  /// No description provided for @pickupDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us where and when to collect your clothes'**
  String get pickupDetailsSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @pickupDate.
  ///
  /// In en, this message translates to:
  /// **'Pickup Date'**
  String get pickupDate;

  /// No description provided for @pickupTime.
  ///
  /// In en, this message translates to:
  /// **'Pickup Time'**
  String get pickupTime;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. gate code, landmark, special instructions'**
  String get notesHint;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get selectTime;

  /// No description provided for @fieldRequiredError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequiredError;

  /// No description provided for @invalidPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get invalidPhoneError;

  /// No description provided for @orderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get orderSummaryTitle;

  /// No description provided for @itemsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsSectionTitle;

  /// No description provided for @pickupInfoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Information'**
  String get pickupInfoSectionTitle;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get deliveryFee;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @orderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Placed!'**
  String get orderConfirmedTitle;

  /// No description provided for @orderConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you! We\'ll pick up your clothes as scheduled.'**
  String get orderConfirmedMessage;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @viewMyOrders.
  ///
  /// In en, this message translates to:
  /// **'View My Orders'**
  String get viewMyOrders;

  /// No description provided for @myOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersTitle;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @noOrdersYetDesc.
  ///
  /// In en, this message translates to:
  /// **'Your laundry orders will appear here'**
  String get noOrdersYetDesc;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Pickup'**
  String get orderStatusPending;

  /// No description provided for @orderStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get orderStatusInProgress;

  /// No description provided for @orderStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for Delivery'**
  String get orderStatusReady;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsTitle;

  /// No description provided for @placedOn.
  ///
  /// In en, this message translates to:
  /// **'Placed on {date}'**
  String placedOn(String date);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About the App'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Alamein Laundry is a demo laundry pickup, wash, iron & delivery ordering app.'**
  String get settingsAboutDesc;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact & Support'**
  String get settingsContact;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Alamein Laundry'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to schedule pickups and track your orders.'**
  String get signInSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInGenericError.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get signInGenericError;

  /// No description provided for @signInUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t connect right now. Check your internet connection and restart the app.'**
  String get signInUnavailableError;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost There'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We need a couple of details before you can place an order.'**
  String get completeProfileSubtitle;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinue;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;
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

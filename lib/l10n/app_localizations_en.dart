// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'الغسالة';

  @override
  String get appTagline => 'Wash. Iron. Delivered to your door.';

  @override
  String get navHome => 'Home';

  @override
  String get navNewOrder => 'New Order';

  @override
  String get navOrders => 'Orders';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreeting => 'Hello!';

  @override
  String get homeWelcomeMessage => 'Fresh, clean clothes without leaving home.';

  @override
  String get homeStartOrder => 'Start New Order';

  @override
  String get homeCategoriesTitle => 'Browse Categories';

  @override
  String get selectItemsTitle => 'Select Your Clothes';

  @override
  String get selectItemsSubtitle => 'Choose items, quantities, and ironing';

  @override
  String get addIroning => 'Add ironing';

  @override
  String get washPrice => 'Wash';

  @override
  String get ironPrice => 'Iron';

  @override
  String get perItem => '/ item';

  @override
  String photosRequiredLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos required',
      one: '1 photo required',
    );
    return '$_temp0';
  }

  @override
  String get photosRequiredError => 'Add a photo for every piece to continue';

  @override
  String get photoSourceTitle => 'Add a photo';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get photoSourceGallery => 'Choose from gallery';

  @override
  String get photoSourceRemove => 'Remove photo';

  @override
  String get noCatalogItemsTitle => 'No items available yet';

  @override
  String get noCatalogItemsDesc =>
      'The clothes catalog hasn\'t been set up yet. Please check back soon.';

  @override
  String itemsSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items selected',
      one: '1 item selected',
      zero: 'No items selected',
    );
    return '$_temp0';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get noItemsSelectedError =>
      'Please select at least one item to continue';

  @override
  String get pickupDetailsTitle => 'Pickup Details';

  @override
  String get pickupDetailsSubtitle =>
      'Tell us where and when to collect your clothes';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get pickupDate => 'Pickup Date';

  @override
  String get pickupTime => 'Pickup Time';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notesHint => 'E.g. gate code, landmark, special instructions';

  @override
  String get selectDate => 'Select date';

  @override
  String get selectTime => 'Select time';

  @override
  String get fieldRequiredError => 'This field is required';

  @override
  String get invalidPhoneError => 'Please enter a valid phone number';

  @override
  String get noTimeSlotsAvailable =>
      'No pickup time slots are available right now. Please check back soon.';

  @override
  String get orderSummaryTitle => 'Order Summary';

  @override
  String get itemsSectionTitle => 'Items';

  @override
  String get pickupInfoSectionTitle => 'Pickup Information';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get deliveryFee => 'Delivery Fee';

  @override
  String get expressFee => 'Express Fee';

  @override
  String get total => 'Total';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get currency => 'EGP';

  @override
  String get deliveryOptionsTitle => 'Delivery Speed';

  @override
  String get deliveryStandardTitle => 'Standard';

  @override
  String get deliveryStandardDesc => 'Arrives within 24 hours';

  @override
  String get deliveryExpressTitle => 'Express';

  @override
  String get deliveryExpressDesc => 'Arrives within 12 hours';

  @override
  String get orderConfirmedTitle => 'Order Placed!';

  @override
  String get orderConfirmedMessage =>
      'Thank you! We\'ll pick up your clothes as scheduled.';

  @override
  String get orderEtaStandard => 'Arrives within 24 hours';

  @override
  String get orderEtaExpress => 'Express: arrives within 12 hours';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get viewMyOrders => 'View My Orders';

  @override
  String get myOrdersTitle => 'My Orders';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get noOrdersYetDesc => 'Your laundry orders will appear here';

  @override
  String get orderStatusPending => 'Pending Pickup';

  @override
  String get orderStatusInProgress => 'In Progress';

  @override
  String get orderStatusReady => 'Ready for Delivery';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderDetailsTitle => 'Order Details';

  @override
  String placedOn(String date) {
    return 'Placed on $date';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAbout => 'About the App';

  @override
  String get settingsAboutDesc =>
      'Alamein Laundry connects you with a professional pickup, wash, iron, and delivery service — right from your phone. Schedule a pickup in a few taps, track every order in real time from pickup to delivery, and get your clothes back fresh, clean, and neatly folded.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsContact => 'Contact & Support';

  @override
  String get settingsContactWhatsapp => 'WhatsApp';

  @override
  String get settingsContactCall => 'Call us';

  @override
  String get settingsContactFacebook => 'Facebook';

  @override
  String get settingsContactUnavailable =>
      'No support contact info has been set up yet.';

  @override
  String get settingsContactLaunchError =>
      'Couldn\'t open that. Please try again.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get signInSubtitle =>
      'Sign in with Google to schedule pickups and track your orders.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInGenericError => 'Sign-in failed. Please try again.';

  @override
  String get signInUnavailableError =>
      'Can\'t connect right now. Check your internet connection and restart the app.';

  @override
  String get completeProfileTitle => 'Almost There';

  @override
  String get completeProfileSubtitle =>
      'We need a couple of details before you can place an order.';

  @override
  String get saveAndContinue => 'Save & Continue';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSignOut => 'Sign out';
}

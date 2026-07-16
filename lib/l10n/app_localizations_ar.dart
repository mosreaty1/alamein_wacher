// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'مغسلة العلمين';

  @override
  String get appTagline => 'غسيل. كي. توصيل لباب بيتك.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navNewOrder => 'طلب جديد';

  @override
  String get navOrders => 'طلباتي';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeGreeting => 'أهلاً بك!';

  @override
  String get homeWelcomeMessage => 'ملابس نظيفة ومكوية دون مغادرة المنزل.';

  @override
  String get homeStartOrder => 'ابدأ طلب جديد';

  @override
  String get homeOurServices => 'خدماتنا';

  @override
  String get serviceWashTitle => 'غسيل';

  @override
  String get serviceWashDesc => 'تنظيف عميق لجميع أنواع الأقمشة';

  @override
  String get serviceIronTitle => 'كي';

  @override
  String get serviceIronDesc => 'مظهر أنيق وخالٍ من التجاعيد';

  @override
  String get serviceWashIronTitle => 'غسيل وكي';

  @override
  String get serviceWashIronDesc => 'عناية كاملة في طلب واحد';

  @override
  String get serviceDeliveryTitle => 'استلام وتوصيل';

  @override
  String get serviceDeliveryDesc => 'نأتي إليك ذهابًا وإيابًا';

  @override
  String get homeHowItWorks => 'كيف تعمل الخدمة';

  @override
  String get howItWorksStep1Title => 'احجز موعد استلام';

  @override
  String get howItWorksStep1Desc => 'اختر ملابسك وموعد الاستلام المناسب';

  @override
  String get howItWorksStep2Title => 'نقوم بالغسيل والكي';

  @override
  String get howItWorksStep2Desc => 'بعناية فائقة من فريقنا المتخصص';

  @override
  String get howItWorksStep3Title => 'نوصلها إليك';

  @override
  String get howItWorksStep3Desc => 'ملابس نظيفة ومكوية أمام باب منزلك';

  @override
  String get selectItemsTitle => 'اختر ملابسك';

  @override
  String get selectItemsSubtitle => 'حدد الأصناف والكميات وخدمة الكي';

  @override
  String get itemShirt => 'قميص';

  @override
  String get itemTShirt => 'تي شيرت';

  @override
  String get itemPants => 'بنطلون';

  @override
  String get itemDress => 'فستان';

  @override
  String get itemThobeAbaya => 'ثوب / عباية';

  @override
  String get itemJacket => 'جاكيت / معطف';

  @override
  String get itemBedsheet => 'ملاءة سرير';

  @override
  String get itemTowel => 'منشفة';

  @override
  String get itemSuit => 'بدلة (قطعتين)';

  @override
  String get itemBlanket => 'بطانية';

  @override
  String get itemOther => 'صنف آخر';

  @override
  String get addIroning => 'إضافة كي';

  @override
  String get washPrice => 'غسيل';

  @override
  String get ironPrice => 'كي';

  @override
  String get perItem => '/ للقطعة';

  @override
  String itemsSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اختيار $count صنف',
      many: 'تم اختيار $count صنفًا',
      few: 'تم اختيار $count أصناف',
      two: 'تم اختيار صنفين',
      one: 'تم اختيار صنف واحد',
      zero: 'لم يتم اختيار أي صنف',
    );
    return '$_temp0';
  }

  @override
  String get continueButton => 'متابعة';

  @override
  String get noItemsSelectedError => 'يرجى اختيار صنف واحد على الأقل للمتابعة';

  @override
  String get pickupDetailsTitle => 'تفاصيل الاستلام';

  @override
  String get pickupDetailsSubtitle => 'أخبرنا أين ومتى نستلم ملابسك';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get city => 'المدينة';

  @override
  String get pickupDate => 'تاريخ الاستلام';

  @override
  String get pickupTime => 'وقت الاستلام';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get notesHint => 'مثال: رمز البوابة، علامة مميزة، تعليمات خاصة';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get selectTime => 'اختر الوقت';

  @override
  String get fieldRequiredError => 'هذا الحقل مطلوب';

  @override
  String get invalidPhoneError => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String get orderSummaryTitle => 'ملخص الطلب';

  @override
  String get itemsSectionTitle => 'الأصناف';

  @override
  String get pickupInfoSectionTitle => 'معلومات الاستلام';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get total => 'الإجمالي';

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get currency => 'جنيه';

  @override
  String get orderConfirmedTitle => 'تم إنشاء طلبك!';

  @override
  String get orderConfirmedMessage =>
      'شكرًا لك! سنقوم باستلام ملابسك في الموعد المحدد.';

  @override
  String get orderNumber => 'رقم الطلب';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get viewMyOrders => 'عرض طلباتي';

  @override
  String get myOrdersTitle => 'طلباتي';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get noOrdersYetDesc => 'ستظهر طلبات الغسيل الخاصة بك هنا';

  @override
  String get orderStatusPending => 'بانتظار الاستلام';

  @override
  String get orderStatusInProgress => 'قيد التنفيذ';

  @override
  String get orderStatusReady => 'جاهز للتوصيل';

  @override
  String get orderStatusDelivered => 'تم التوصيل';

  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';

  @override
  String placedOn(String date) {
    return 'تم الطلب في $date';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String get settingsAboutDesc =>
      'مغسلة العلمين تطبيق تجريبي لطلب خدمات استلام وغسيل وكي وتوصيل الملابس.';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get settingsContact => 'التواصل والدعم';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get signInTitle => 'مرحبًا بك في مغسلة العلمين';

  @override
  String get signInSubtitle =>
      'سجّل الدخول بحساب جوجل لحجز مواعيد الاستلام ومتابعة طلباتك.';

  @override
  String get signInWithGoogle => 'تسجيل الدخول بحساب جوجل';

  @override
  String get signInGenericError => 'فشل تسجيل الدخول. يرجى المحاولة مرة أخرى.';

  @override
  String get signInUnavailableError =>
      'تعذّر الاتصال الآن. تحقق من اتصالك بالإنترنت وأعد فتح التطبيق.';

  @override
  String get completeProfileTitle => 'خطوة أخيرة';

  @override
  String get completeProfileSubtitle =>
      'نحتاج بعض البيانات قبل أن تتمكن من إنشاء طلب.';

  @override
  String get saveAndContinue => 'حفظ ومتابعة';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsSignOut => 'تسجيل الخروج';
}

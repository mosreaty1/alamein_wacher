import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/app_popup_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    // The app must keep working offline/local-only even if Firebase can't
    // be reached (no network, misconfigured project, etc.) — order sync to
    // Firestore is best-effort, not a hard requirement to launch.
    debugPrint('Firebase.initializeApp failed: $error\n$stackTrace');
  }

  // Push notifications (Firebase Cloud Messaging, sent from the Firebase
  // Console targeting the "all_users" topic — see docs/README.md). Every
  // device subscribes to that topic so the admin doesn't need to manage
  // individual device tokens. Mobile-only, and must never block startup.
  if (!kIsWeb) {
    try {
      await FirebaseMessaging.instance.requestPermission();
      await FirebaseMessaging.instance.subscribeToTopic('all_users');
    } catch (error, stackTrace) {
      debugPrint('FirebaseMessaging setup failed: $error\n$stackTrace');
    }
  }

  await initializeDateFormatting('en');
  await initializeDateFormatting('ar');

  final localeProvider = LocaleProvider();
  await localeProvider.loadSavedLocale();

  final ordersProvider = OrdersProvider();
  await ordersProvider.loadOrders();

  runApp(AlameinLaundryApp(
    localeProvider: localeProvider,
    ordersProvider: ordersProvider,
  ));
}

class AlameinLaundryApp extends StatelessWidget {
  final LocaleProvider localeProvider;
  final OrdersProvider ordersProvider;

  const AlameinLaundryApp({
    super.key,
    required this.localeProvider,
    required this.ordersProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
        ChangeNotifierProvider<OrdersProvider>.value(value: ordersProvider),
        ChangeNotifierProvider<CatalogProvider>(
          create: (_) => CatalogProvider()..initialize(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider()..initialize(),
        ),
        ChangeNotifierProxyProvider2<CatalogProvider, SettingsProvider,
            CartProvider>(
          create: (_) => CartProvider(),
          update: (_, catalog, settings, cart) => (cart ?? CartProvider())
            ..syncCatalog(catalog.items)
            ..syncDeliveryFee(settings.deliveryFee)
            ..syncExpressFee(settings.expressFee),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initialize(),
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) {
          return MaterialApp(
            title: 'الغسالة',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: locale.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const SplashScreen(),
            builder: (context, child) {
              final settings = context.watch<SettingsProvider>();
              if (settings.popupEnabled) {
                return const AppPopupScreen();
              }
              return child!;
            },
          );
        },
      ),
    );
  }
}

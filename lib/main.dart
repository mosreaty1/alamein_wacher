import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/cart_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/orders_provider.dart';
import 'screens/root_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) {
          return MaterialApp(
            title: 'Alamein Laundry',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: locale.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const RootShell(),
          );
        },
      ),
    );
  }
}

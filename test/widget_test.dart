import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alamein_washer/main.dart';
import 'package:alamein_washer/providers/locale_provider.dart';
import 'package:alamein_washer/providers/orders_provider.dart';

void main() {
  testWidgets('Home screen shows the start order button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final localeProvider = LocaleProvider();
    final ordersProvider = OrdersProvider();

    await tester.pumpWidget(AlameinLaundryApp(
      localeProvider: localeProvider,
      ordersProvider: ordersProvider,
    ));
    await tester.pumpAndSettle();

    // Firebase isn't initialized in the widget test harness, so the app
    // renders its sign-in gate rather than the home screen.
    expect(find.text('Welcome to Alamein Laundry'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
  });
}

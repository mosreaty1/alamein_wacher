import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';
import 'orders_history_screen.dart';
import 'select_items_screen.dart';
import 'settings_screen.dart';

/// Bottom nav has 4 visible destinations: Home, New Order, Orders, Settings.
/// "New Order" (index 1) is an action that pushes the order flow rather than
/// a real tab, so only indices 0, 2 and 3 map to pages in [_pages].
class RootShell extends StatefulWidget {
  /// Index in the *displayed* nav bar space (0=Home, 2=Orders, 3=Settings).
  final int initialIndex;

  const RootShell({super.key, this.initialIndex = 0});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  static const _pages = [
    HomeScreen(),
    OrdersHistoryScreen(),
    SettingsScreen(),
  ];

  late int _tabIndex = _tabIndexForDisplayed(widget.initialIndex);

  static int _tabIndexForDisplayed(int displayed) {
    switch (displayed) {
      case 2:
        return 1;
      case 3:
        return 2;
      default:
        return 0;
    }
  }

  static int _displayedForTab(int tab) {
    switch (tab) {
      case 1:
        return 2;
      case 2:
        return 3;
      default:
        return 0;
    }
  }

  void _onTap(int displayedIndex) {
    if (displayedIndex == 1) {
      context.read<CartProvider>().clear();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SelectItemsScreen()),
      );
      return;
    }
    setState(() => _tabIndex = _tabIndexForDisplayed(displayedIndex));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _displayedForTab(_tabIndex),
        onTap: _onTap,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_circle_outline),
            label: l10n.navNewOrder,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            activeIcon: const Icon(Icons.receipt_long),
            label: l10n.navOrders,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

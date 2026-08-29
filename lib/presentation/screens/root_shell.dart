import 'package:flutter/material.dart';

import '../../core/extensions/build_context_extensions.dart';
import 'alerts_screen.dart';
import 'settings_screen.dart';
import 'ticker_list_screen.dart';

/// Hosts the three tab-bar destinations (list/alerts/settings). The coin
/// detail screen is pushed on top instead — the design hides the tab bar
/// there, so it isn't one of this shell's tabs.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    TickerListScreen(),
    AlertsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: context.l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.notifications_outlined),
            label: context.l10n.alertsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: context.l10n.settingsTab,
          ),
        ],
      ),
    );
  }
}

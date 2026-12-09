import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pooja_text.dart';

/// Bottom tabs of the App Store pooja app: Today, Calendar, Poojas, Home
/// (Vastu) and Family. Each tab keeps its own navigation stack.
class PoojaShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const PoojaShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    // Tamil, Malayalam, Telugu and Kannada words run wide: a slightly
    // smaller label keeps each tab name on one line.
    final wideScript = const {
      'ta',
      'ml',
      'te',
      'kn',
    }.contains(Localizations.localeOf(context).languageCode);
    final base = NavigationBarTheme.of(context);
    Widget bar = NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.wb_twilight_outlined),
          selectedIcon: const Icon(Icons.wb_twilight),
          label: t.tabToday,
        ),
        NavigationDestination(
          icon: const Icon(Icons.event_note_outlined),
          selectedIcon: const Icon(Icons.event_note),
          label: t.tabCalendar,
        ),
        NavigationDestination(
          icon: const Icon(Icons.temple_hindu_outlined),
          selectedIcon: const Icon(Icons.temple_hindu),
          label: t.tabPoojas,
        ),
        NavigationDestination(
          icon: const Icon(Icons.home_work_outlined),
          selectedIcon: const Icon(Icons.home_work),
          label: t.tabHome,
        ),
        NavigationDestination(
          icon: const Icon(Icons.diversity_3_outlined),
          selectedIcon: const Icon(Icons.diversity_3),
          label: t.tabFamily,
        ),
      ],
    );
    if (wideScript) {
      bar = NavigationBarTheme(
        data: base.copyWith(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) =>
                (base.labelTextStyle?.resolve(states) ??
                        Theme.of(context).textTheme.labelMedium)
                    ?.copyWith(fontSize: 10.5),
          ),
        ),
        child: bar,
      );
    }
    return Scaffold(body: navigationShell, bottomNavigationBar: bar);
  }
}

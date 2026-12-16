import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import 'today_widget_sync.dart';

/// Whether this device can show the Today widget. Android ships it with
/// the app; the iOS widget needs its one-time Xcode setup first
/// (ios/widget_source/README.md), so iPhones don't offer it yet.
bool get todayWidgetAvailable =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// How to put the Today widget on the home screen: one tap where the
/// launcher allows it (Android 8+), and the steps by hand.
class AddWidgetPage extends StatefulWidget {
  const AddWidgetPage({super.key});

  @override
  State<AddWidgetPage> createState() => _AddWidgetPageState();
}

class _AddWidgetPageState extends State<AddWidgetPage> {
  bool _canPin = false;

  @override
  void initState() {
    super.initState();
    _checkPin();
  }

  Future<void> _checkPin() async {
    if (!todayWidgetAvailable) return;
    try {
      final supported = await HomeWidget.isRequestPinWidgetSupported();
      if (mounted) setState(() => _canPin = supported ?? false);
    } catch (_) {
      // Older launchers: the steps by hand still work.
    }
  }

  Future<void> _pin() async {
    try {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: TodayWidgetIds.androidProvider,
      );
    } catch (_) {
      if (mounted) setState(() => _canPin = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.todayAddWidget)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // A small picture of the widget.
          Center(
            child: Container(
              width: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1C2150), Color(0xFF4A3577)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.5),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.wb_twilight_rounded, color: AppColors.primary),
                  SizedBox(height: 10),
                  _Bar(width: 140),
                  SizedBox(height: 8),
                  _Bar(width: 100, color: Color(0xFFF59AB0)),
                  SizedBox(height: 8),
                  _Bar(width: 120, color: Color(0xFF7FE0B0)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.todayWidgetBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          if (_canPin) ...[
            FilledButton.icon(
              onPressed: _pin,
              icon: const Icon(Icons.add_to_home_screen_rounded),
              label: Text(l10n.todayWidgetPin),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            l10n.todayWidgetSteps,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double width;
  final Color color;

  const _Bar({required this.width, this.color = Colors.white70});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 10,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(5),
    ),
  );
}

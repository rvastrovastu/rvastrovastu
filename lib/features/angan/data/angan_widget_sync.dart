import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../l10n/app_localizations.dart';
import '../../today_widget/today_widget_sync.dart' show TodayWidgetIds;
import '../domain/angan.dart';
import '../presentation/scene/angan_scene.dart';
import '../presentation/scene/angan_scene_input.dart';

/// Names shared with the native widgets (Android provider, iOS kind).
abstract final class AnganWidgetIds {
  static const iOSKind = 'AnganWidget';
  static const androidProvider = 'com.rvastrovastu.app.AnganWidgetProvider';

  /// Keys the native widgets read.
  static const image = 'angan_image';
  static const title = 'angan_title';
  static const status = 'angan_status';
}

/// The part of the scene the square widget shows: the plant and its kot.
const anganWidgetViewBox = '50 150 260 260';

final anganWidgetSyncProvider = Provider<AnganWidgetSync>(
  (ref) => AnganWidgetSync(),
);

/// Draws the angan into an image for the home-screen widget whenever it
/// changes (an act, a new day, morning to evening).
class AnganWidgetSync {
  String? _lastKey;
  Timer? _debounce;
  bool _running = false;

  static bool get _supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  void sync(
    AnganState state,
    AnganSky sky,
    bool morning,
    AppLocalizations l10n,
  ) {
    if (!_supported || !state.setup) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final svg = cropScene(
      anganSceneSvg(
        anganSceneInput(
          state: state,
          today: today,
          sky: sky,
          morning: morning,
          l10n: l10n,
        ),
      ),
      anganWidgetViewBox,
    );
    final title = state.displayName(l10n.anganPlantName(state.plant));
    final status = state.purnaOn(today)
        ? l10n.anganCardPurna(state.sadhana)
        : l10n.anganCardTodo(state.actsDoneOn(today), state.sadhana);
    final key = '$title|$status|${svg.hashCode}';
    if (key == _lastKey) return;
    _lastKey = key;
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 800),
      () => _write(svg, title, status),
    );
  }

  Future<void> _write(String svg, String title, String status) async {
    if (_running) {
      _lastKey = null;
      return;
    }
    _running = true;
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId(TodayWidgetIds.appGroup);
      }
      const size = Size(300, 300);
      final image = await rasterizeSvg(svg, size, pixelRatio: 2);
      await HomeWidget.renderFlutterWidget(
        SizedBox(
          width: size.width,
          height: size.height,
          child: RawImage(image: image, fit: BoxFit.cover),
        ),
        key: AnganWidgetIds.image,
        logicalSize: size,
        pixelRatio: 2,
      );
      image.dispose();
      await HomeWidget.saveWidgetData<String>(AnganWidgetIds.title, title);
      await HomeWidget.saveWidgetData<String>(AnganWidgetIds.status, status);
      await HomeWidget.updateWidget(
        iOSName: AnganWidgetIds.iOSKind,
        qualifiedAndroidName: AnganWidgetIds.androidProvider,
      );
    } catch (error) {
      // No widget added, no App Group yet, or a test run: nothing to do.
      debugPrint('[ANGAN WIDGET] sync skipped: $error');
    } finally {
      _running = false;
    }
  }
}

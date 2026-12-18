import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../festivals/domain/entities/calendar_observance.dart';
import '../../festivals/guide/presentation/puja_guide_route.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';

/// One step of a pooja's vidhi.
class VidhiStep {
  final String title;
  final String text;
  final String? mantra;

  const VidhiStep(this.title, this.text, [this.mantra]);
}

/// Samagri and steps of one pooja.
class Vidhi {
  final List<String> samagri;
  final List<VidhiStep> steps;

  const Vidhi(this.samagri, this.steps);
}

/// Reads `assets/pandit_vidhi/<lang>.json`, falling back to English.
final vidhiProvider = FutureProvider.family<Vidhi?, (Pooja, String)>((
  ref,
  key,
) async {
  final (pooja, lang) = key;
  Future<Map<String, dynamic>?> load(String code) async {
    try {
      return jsonDecode(
            await rootBundle.loadString('assets/pandit_vidhi/$code.json'),
          )
          as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  final json =
      (await load(lang))?[pooja.name] ?? (await load('en'))?[pooja.name];
  if (json is! Map) return null;
  return Vidhi(
    [for (final s in json['samagri'] as List) '$s'],
    [
      for (final s in json['steps'] as List)
        VidhiStep(
          (s as Map)['title'] as String,
          s['text'] as String,
          s['mantra'] as String?,
        ),
    ],
  );
});

/// The full festival guide that matches a pooja, where the app has one.
const _festivalGuide = {
  Pooja.ganesh: ObservanceId.ganeshChaturthi,
  Pooja.lakshmi: ObservanceId.diwali,
  Pooja.rudrabhishek: ObservanceId.mahaShivaratri,
};

/// Samagri checklist and the vidhi, step by step. The pandit moves the
/// current step; the family's screen follows live. Also usable before the
/// day, to get the samagri ready.
class LiveVidhiPage extends ConsumerWidget {
  final String bookingId;
  final bool asPandit;

  const LiveVidhiPage({
    super.key,
    required this.bookingId,
    this.asPandit = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (asPandit) {
      final inbox = ref.watch(panditInboxProvider);
      final booking = inbox.value?.where((b) => b.id == bookingId).firstOrNull;
      if (booking == null) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.panditSamagriAndVidhi)),
          body: inbox.isLoading
              ? const Center(child: CircularProgressIndicator())
              : PanditMessage(
                  icon: Icons.search_off_rounded,
                  text: l10n.panditLoadFailed,
                ),
        );
      }
      return _VidhiView(booking: booking, asPandit: true);
    }
    final live = ref.watch(panditBookingStreamProvider(bookingId));
    // The stream needs a live connection; fall back to the bookings list.
    final booking =
        live.value ??
        ref
            .watch(myPanditBookingsProvider)
            .value
            ?.where((b) => b.id == bookingId)
            .firstOrNull;
    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.panditSamagriAndVidhi)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _VidhiView(booking: booking, asPandit: false);
  }
}

class _VidhiView extends ConsumerStatefulWidget {
  final PanditBooking booking;
  final bool asPandit;

  const _VidhiView({required this.booking, required this.asPandit});

  @override
  ConsumerState<_VidhiView> createState() => _VidhiViewState();
}

class _VidhiViewState extends ConsumerState<_VidhiView> {
  final Set<int> _have = {};
  late int _step = widget.booking.vidhiStep;
  late PanditBookingStatus _status = widget.booking.status;
  final _keys = <int, GlobalKey>{};
  bool _busy = false;

  @override
  void didUpdateWidget(covariant _VidhiView old) {
    super.didUpdateWidget(old);
    // The family follows the pandit's step.
    if (!widget.asPandit && widget.booking.vidhiStep != _step) {
      _step = widget.booking.vidhiStep;
      _scrollToStep();
    }
    if (!widget.asPandit) _status = widget.booking.status;
  }

  void _scrollToStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[_step]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          alignment: 0.2,
        );
      }
    });
  }

  Future<void> _goTo(int step, int count) async {
    final next = step.clamp(0, count - 1);
    setState(() => _step = next);
    _scrollToStep();
    try {
      await ref
          .read(panditRepositoryProvider)
          .setVidhiStep(widget.booking.id, next);
    } catch (error) {
      debugPrint('[VIDHI] step not shared: $error');
    }
  }

  Future<void> _act(String action) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final status = await ref
          .read(panditRepositoryProvider)
          .act(widget.booking.id, action);
      if (status != null) {
        setState(() => _status = PanditBookingStatus.parse(status));
      }
      ref.invalidate(panditInboxProvider);
      if (action == 'complete' && mounted) context.pop();
    } on PanditRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(refusalText(l10n, e.code))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = widget.booking;
    final pooja = b.pooja;
    final vidhi = pooja == null
        ? null
        : ref.watch(vidhiProvider((pooja, l10n.localeName))).value;
    final guide = _festivalGuide[pooja];
    final count = vidhi?.steps.length ?? 0;
    final live = _status == PanditBookingStatus.inProgress;

    return Scaffold(
      appBar: AppBar(title: Text(poojaLabel(l10n, pooja))),
      bottomNavigationBar: widget.asPandit && vidhi != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: live
                    ? Row(
                        children: [
                          IconButton.outlined(
                            key: const ValueKey('vidhiPrev'),
                            onPressed: _step > 0
                                ? () => _goTo(_step - 1, count)
                                : null,
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _step < count - 1
                                ? FilledButton.icon(
                                    key: const ValueKey('vidhiNext'),
                                    onPressed: () => _goTo(_step + 1, count),
                                    icon: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    label: Text(
                                      l10n.vidhiNextStep(_step + 2, count),
                                    ),
                                  )
                                : FilledButton.icon(
                                    key: const ValueKey('vidhiComplete'),
                                    onPressed: _busy
                                        ? null
                                        : () => _act('complete'),
                                    icon: const Icon(Icons.check_rounded),
                                    label: Text(l10n.partnerComplete),
                                  ),
                          ),
                        ],
                      )
                    : FilledButton.icon(
                        key: const ValueKey('vidhiStart'),
                        onPressed: _busy || !_status.isOpen
                            ? null
                            : () => _act('start'),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l10n.partnerStartPooja),
                      ),
              ),
            )
          : null,
      body: vidhi == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (!widget.asPandit)
                  Card(
                    color: live
                        ? AppColors.success.withValues(alpha: 0.15)
                        : null,
                    child: ListTile(
                      leading: Icon(
                        live
                            ? Icons.sensors_rounded
                            : Icons.info_outline_rounded,
                        color: live ? AppColors.success : AppColors.accent,
                      ),
                      title: Text(
                        live ? l10n.vidhiLiveNow : l10n.vidhiBeforeDay,
                      ),
                    ),
                  ),
                if (b.isOnline && b.videoLink != null) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const ValueKey('vidhiJoinVideo'),
                    onPressed: () => launchUrl(
                      Uri.parse(b.videoLink!),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.videocam_rounded),
                    label: Text(
                      widget.asPandit
                          ? l10n.partnerOpenVideo
                          : l10n.panditJoinVideo,
                    ),
                  ),
                ],
                if (b.sankalp.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.family_restroom_outlined),
                      title: Text(l10n.panditSankalp),
                      subtitle: Text(
                        b.sankalp
                            .map((n) => n.label(l10n.panditGotraOf))
                            .join(', '),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(l10n.vidhiSamagri, style: theme.textTheme.titleMedium),
                Text(
                  l10n.vidhiSamagriCount(_have.length, vidhi.samagri.length),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                for (final (i, item) in vidhi.samagri.indexed)
                  CheckboxListTile(
                    key: ValueKey('samagri$i'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: _have.contains(i),
                    onChanged: (v) => setState(
                      () => v == true ? _have.add(i) : _have.remove(i),
                    ),
                    title: Text(item),
                  ),
                const SizedBox(height: 16),
                Text(l10n.vidhiSteps, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final (i, step) in vidhi.steps.indexed)
                  _StepTile(
                    key: _keys.putIfAbsent(i, GlobalKey.new),
                    index: i,
                    step: step,
                    current: live && i == _step,
                    done: live && i < _step,
                    onTap: widget.asPandit && live
                        ? () => _goTo(i, count)
                        : null,
                  ),
                if (guide != null)
                  TextButton.icon(
                    onPressed: () => context.push(pujaGuidePath(guide)),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(l10n.vidhiFullGuide),
                  ),
              ],
            ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final int index;
  final VidhiStep step;
  final bool current;
  final bool done;
  final VoidCallback? onTap;

  const _StepTile({
    super.key,
    required this.index,
    required this.step,
    required this.current,
    required this.done,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = current
        ? AppColors.primary
        : done
        ? AppColors.success
        : AppColors.outline;
    return Card(
      key: ValueKey('vidhiStep$index'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color, width: current ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withValues(alpha: 0.2),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.success,
                      )
                    : Text('${index + 1}', style: theme.textTheme.labelMedium),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(step.text, style: theme.textTheme.bodyMedium),
                    if (step.mantra != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        step.mantra!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

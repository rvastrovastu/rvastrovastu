import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/location/device_time_zone.dart';
import '../../../core/theme/app_colors.dart';
import '../data/consultation_repository.dart';
import '../domain/consultation.dart';
import 'consultation_providers.dart';
import '../../home/presentation/widgets/app_drawer.dart' show supportEmail;
import '../../pandit/data/pandit_repository.dart'
    show PanditNotSetUp, PanditRefused;
import '../../pandit/domain/pandit.dart' show MyReview, ReviewKind;
import '../../pandit/presentation/pandit_providers.dart'
    show myReviewsProvider, panditRepositoryProvider;
import '../../pandit/presentation/widgets/pandit_widgets.dart' show refusalText;
import '../../pandit/presentation/widgets/review_widgets.dart';
import 'widgets/consultation_timeline.dart';
import 'widgets/refund_policy.dart';
import 'package:rv_astro_vastu/core/telemetry/telemetry.dart';

/// The user's consultation requests and their status, with a Pay button
/// once a booking is confirmed. Refreshes when the user comes back from
/// the payment page.
class MyConsultationsPage extends ConsumerStatefulWidget {
  const MyConsultationsPage({super.key});

  @override
  ConsumerState<MyConsultationsPage> createState() =>
      _MyConsultationsPageState();
}

class _MyConsultationsPageState extends ConsumerState<MyConsultationsPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(myConsultationsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(myConsultationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.consultMyBookings)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/consult'),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.consultTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myConsultationsProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                error is ConsultationNotSetUp
                    ? l10n.consultNotSetUp
                    : l10n.consultFailed,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          data: (requests) => requests.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(32),
                  children: [
                    const Icon(
                      Icons.event_available_rounded,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.consultNoBookings,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _BookingCard(request: requests[i]),
                ),
        ),
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final ConsultationRequest request;

  const _BookingCard({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final deviceZone = ref.watch(deviceTimeZoneProvider).value;
    tz.Location zone;
    try {
      zone = tz.getLocation(
        deviceZone ?? ConsultationConfig.consultantTimezone,
      );
    } catch (_) {
      zone = tz.getLocation(ConsultationConfig.consultantTimezone);
    }
    final local = tz.TZDateTime.from(request.slotStart, zone);
    final when =
        '${DateFormat.yMMMEd(l10n.localeName).format(local)} · '
        '${DateFormat.jm(l10n.localeName).format(local)}';
    final color = switch (request.status) {
      ConsultationStatus.requested => AppColors.accent,
      ConsultationStatus.confirmed => AppColors.primary,
      ConsultationStatus.paid => AppColors.success,
      ConsultationStatus.completed => AppColors.textSecondary,
      ConsultationStatus.cancelled => AppColors.textMuted,
    };
    final canCancel =
        request.status == ConsultationStatus.requested &&
        request.id != null &&
        request.slotStart.isAfter(DateTime.now().toUtc());

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.consultTopic(request.topic.name),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.6)),
                ),
                child: Text(
                  l10n.consultStatus(request.status.name),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(when, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 2),
          Text(
            '${l10n.consultMinutes(request.minutes)} · '
            '${l10n.consultMode(request.mode.name)} · ${request.priceLabel}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ConsultationTimeline(
            status: request.status,
            slotStart: request.slotStart,
            createdAt: request.createdAt,
          ),
          if ((request.status == ConsultationStatus.requested ||
                  request.status == ConsultationStatus.confirmed) &&
              request.id != null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.consultPayLater,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _pay(context, ref, request.id!),
                icon: const Icon(Icons.lock_rounded, size: 18),
                label: Text(l10n.consultPay(request.priceLabel)),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (request.status == ConsultationStatus.paid) ...[
            const SizedBox(height: 8),
            Text(
              l10n.consultPaidNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (request.slotStart.isAfter(DateTime.now().toUtc()))
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const RefundPolicyLink(),
                  TextButton.icon(
                    key: const ValueKey('consultChange'),
                    onPressed: () => _askToChange(context, request, when),
                    icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                    label: Text(l10n.consultChange),
                  ),
                ],
              )
            else
              const SizedBox(height: 10),
          ],
          if (request.status == ConsultationStatus.completed &&
              request.id != null)
            _ConsultationReview(requestId: request.id!),
          if (canCancel)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      content: Text(l10n.consultCancelConfirm),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(l10n.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(l10n.consultCancel),
                        ),
                      ],
                    ),
                  );
                  if (ok != true) return;
                  try {
                    await ref
                        .read(consultationRepositoryProvider)
                        .cancel(request.id!);
                  } catch (error, stack) {
                    Telemetry.recordError(error, stack, reason: 'consult_cancel');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.consultFailed)),
                      );
                    }
                  }
                  ref.invalidate(myConsultationsProvider);
                },
                child: Text(l10n.consultCancel),
              ),
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Paid sessions are changed or refunded by hand: open an email with the
  /// booking details filled in, so the request reaches the astrologer.
  static Future<void> _askToChange(
    BuildContext context,
    ConsultationRequest request,
    String when,
  ) async {
    final l10n = context.l10n;
    final body = [
      '${l10n.consultTopic(request.topic.name)} · '
          '${l10n.consultMinutes(request.minutes)}',
      when,
      '${l10n.consultName}: ${request.name}',
      '${l10n.consultPhone}: ${request.phone}',
      if (request.id != null) 'Ref: ${request.id}',
      '',
    ].join('\n');
    await launchUrl(
      Uri(
        scheme: 'mailto',
        path: supportEmail,
        query:
            'subject=${Uri.encodeComponent(l10n.consultChangeSubject)}'
            '&body=${Uri.encodeComponent(body)}',
      ),
    );
  }

  /// Opens Stripe Checkout for this booking in the browser.
  static Future<void> _pay(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final url = await ref
          .read(consultationRepositoryProvider)
          .checkoutUrl(id);
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened) throw StateError('Could not open $url');
    } on ConsultationNotSetUp {
      messenger.showSnackBar(SnackBar(content: Text(l10n.consultNotSetUp)));
    } catch (error) {
      debugPrint('[CONSULT] payment failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.consultPayFailed)));
    }
  }
}

/// Rate a finished consultation, or see and change the family's rating.
class _ConsultationReview extends ConsumerWidget {
  final String requestId;

  const _ConsultationReview({required this.requestId});

  Future<void> _rate(
    BuildContext context,
    WidgetRef ref,
    MyReview? mine,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final result = await showReviewDialog(
      context,
      title: l10n.reviewRateConsultTitle,
      hint: l10n.reviewConsultHint,
      rating: mine?.rating,
      comment: mine?.comment,
    );
    if (result == null) return;
    String message;
    try {
      await ref
          .read(panditRepositoryProvider)
          .saveReview(
            ReviewKind.consultation,
            requestId,
            rating: result.$1,
            comment: result.$2,
          );
      message = l10n.reviewThanks;
    } on PanditRefused catch (e) {
      message = refusalText(l10n, e.code);
    } on PanditNotSetUp {
      message = l10n.panditNotSetUp;
    } catch (_) {
      message = l10n.panditActionFailed;
    }
    ref.invalidate(myReviewsProvider);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reviews = ref.watch(myReviewsProvider);
    MyReview? mine;
    for (final r in reviews.value ?? const <MyReview>[]) {
      if (r.kind == ReviewKind.consultation && r.id == requestId) mine = r;
    }
    if (mine != null) {
      final review = mine;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: YourReviewLine(
          review: review,
          onEdit: () => _rate(context, ref, review),
        ),
      );
    }
    // Don't offer a second review while the family's own are loading.
    if (!reviews.hasValue) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          key: ValueKey('consultRate_$requestId'),
          onPressed: () => _rate(context, ref, null),
          icon: const Icon(Icons.star_rounded),
          label: Text(l10n.reviewRateConsult),
        ),
      ),
    );
  }
}

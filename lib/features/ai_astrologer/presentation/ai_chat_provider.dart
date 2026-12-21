import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/language_provider.dart';
import '../../astrology/presentation/providers/astrology_provider.dart';
import '../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../dasha/presentation/providers/dasha_provider.dart';
import '../../gochar/presentation/providers/gochar_provider.dart';
import '../../membership/domain/membership.dart';
import '../../membership/presentation/providers/membership_provider.dart';
import '../data/ai_astrologer_service.dart';
import '../domain/ai_guide.dart';
import '../domain/chart_context.dart';
import 'package:rv_astro_vastu/features/dasha/domain/dasha_birth_instant.dart';
import 'package:rv_astro_vastu/core/telemetry/telemetry.dart';

final aiAstrologerServiceProvider = Provider<AiAstrologerService>(
  (ref) => SupabaseAiAstrologerService(),
);

/// The active profile's chart summary for the AI, or null without one.
final aiChartContextProvider = FutureProvider<Map<String, Object?>?>((
  ref,
) async {
  final kundali = await ref.watch(kundaliProvider.future);
  final profile = ref.watch(birthProfileProvider);
  if (kundali == null || profile == null) return null;

  final birth = dashaBirthDataFor(profile, kundali);
  final gochar = await ref
      .watch(gocharReportProvider.future)
      .catchError((Object _) => null);

  return buildChartContext(
    kundali: kundali,
    today: DateTime.now(),
    mahadasha: ref.watch(currentDashaProvider(birth)),
    antardasha: ref.watch(currentAntardashaProvider(birth)),
    gochar: gochar,
  );
});

class AiMessage {
  final bool fromUser;
  final String text;

  const AiMessage({required this.fromUser, required this.text});
}

enum AiProblem { none, limit, unavailable }

class AiChatState {
  final AiGuide guide;
  final List<AiMessage> messages;
  final bool sending;
  final AiAllowance? allowance;
  final AiProblem problem;

  /// The current question's thread; follow-ups in it can be free.
  final String? threadId;

  /// Free follow-ups still open on the last answer.
  final int followUpsLeft;

  /// The last answer used none of the allowance (the guide couldn't
  /// answer it).
  final bool lastNotCounted;

  const AiChatState({
    this.guide = AiGuide.disha,
    this.messages = const [],
    this.sending = false,
    this.allowance,
    this.problem = AiProblem.none,
    this.threadId,
    this.followUpsLeft = 0,
    this.lastNotCounted = false,
  });

  /// Out of questions. A free follow-up can still be asked.
  bool get limitReached =>
      problem == AiProblem.limit ||
      (allowance != null && allowance!.remaining <= 0);

  /// The next question would be a free follow-up.
  bool get canFollowUp => threadId != null && followUpsLeft > 0;

  /// Nothing can be asked until more questions are bought or tomorrow.
  bool get locked =>
      limitReached && !canFollowUp && !(allowance?.premium ?? false);

  AiChatState copyWith({
    AiGuide? guide,
    List<AiMessage>? messages,
    bool? sending,
    AiAllowance? allowance,
    AiProblem? problem,
    String? Function()? threadId,
    int? followUpsLeft,
    bool? lastNotCounted,
  }) => AiChatState(
    guide: guide ?? this.guide,
    messages: messages ?? this.messages,
    sending: sending ?? this.sending,
    allowance: allowance ?? this.allowance,
    problem: problem ?? this.problem,
    threadId: threadId != null ? threadId() : this.threadId,
    followUpsLeft: followUpsLeft ?? this.followUpsLeft,
    lastNotCounted: lastNotCounted ?? this.lastNotCounted,
  );
}

/// A random version-4 UUID for a question's thread.
String newThreadId([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// The AI question pack with its store price, or null when unavailable.
final aiPackOfferProvider = FutureProvider.autoDispose<AiPackOffer?>((
  ref,
) async {
  try {
    await ref.read(membershipProvider.future);
    return await ref.watch(purchasesServiceProvider).aiPackOffer();
  } catch (_) {
    return null;
  }
});

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);

/// The conversation for this app session.
class AiChatNotifier extends Notifier<AiChatState> {
  @override
  AiChatState build() {
    Future.microtask(_loadStatus);
    return const AiChatState();
  }

  Future<void> _loadStatus() async {
    final allowance = await ref.read(aiAstrologerServiceProvider).status();
    if (allowance != null) state = state.copyWith(allowance: allowance);
  }

  /// Re-reads the allowance after a pack purchase. The store can take a
  /// few seconds to report it, so this tries a few times.
  Future<bool> refreshAfterPurchase({
    Duration wait = const Duration(seconds: 2),
  }) async {
    for (var attempt = 0; attempt < 4; attempt++) {
      final allowance = await ref.read(aiAstrologerServiceProvider).status();
      if (allowance != null && allowance.remaining > 0) {
        state = state.copyWith(allowance: allowance, problem: AiProblem.none);
        return true;
      }
      await Future<void>.delayed(wait);
    }
    return false;
  }

  /// Opens [guide]'s conversation. Switching guide starts afresh.
  void openGuide(AiGuide guide) {
    if (guide == state.guide) return;
    state = AiChatState(guide: guide, allowance: state.allowance);
  }

  /// Starts a new question: the next one is counted, with fresh follow-ups.
  void newQuestion() {
    state = AiChatState(guide: state.guide, allowance: state.allowance);
  }

  Future<void> ask(String question) async {
    final text = question.trim();
    if (text.isEmpty || state.sending) return;

    final chart = await ref.read(aiChartContextProvider.future);
    if (chart == null) return;

    final followUp = state.canFollowUp && state.messages.isNotEmpty;
    final threadId = followUp ? state.threadId! : newThreadId();
    // A new question doesn't carry the earlier conversation along.
    final earlier = followUp ? state.messages : const <AiMessage>[];
    final history = [
      for (final m in earlier) (fromUser: m.fromUser, text: m.text),
    ];
    state = state.copyWith(
      messages: [...state.messages, AiMessage(fromUser: true, text: text)],
      sending: true,
      problem: AiProblem.none,
      lastNotCounted: false,
    );

    try {
      AiAnswer answer;
      String thread = threadId;
      try {
        answer = await ref
            .read(aiAstrologerServiceProvider)
            .ask(
              question: text,
              chart: chart,
              history: history,
              language: ref.read(languageProvider).code,
              guide: state.guide.id,
              threadId: thread,
              followUp: followUp,
            );
      } on AiFollowUpUsed {
        // The free follow-ups ran out meanwhile: ask it as a new question.
        thread = newThreadId();
        answer = await ref
            .read(aiAstrologerServiceProvider)
            .ask(
              question: text,
              chart: chart,
              history: history,
              language: ref.read(languageProvider).code,
              guide: state.guide.id,
              threadId: thread,
            );
      }
      final opensThread = answer.counted || answer.followUp;
      state = state.copyWith(
        messages: [
          ...state.messages,
          AiMessage(fromUser: false, text: answer.text),
        ],
        sending: false,
        allowance: answer.allowance,
        threadId: () => opensThread ? thread : null,
        followUpsLeft: opensThread ? answer.followUpsLeft : 0,
        lastNotCounted: !answer.counted && !answer.followUp,
      );
      Telemetry.event(answer.followUp ? 'ai_follow_up' : 'ai_answered');
    } on AiLimitReached catch (e) {
      Telemetry.event('ai_limit_reached');
      state = state.copyWith(
        sending: false,
        allowance: e.allowance,
        problem: AiProblem.limit,
      );
    } catch (error, stack) {
      Telemetry.recordError(error, stack, reason: 'ask_ai');
      state = state.copyWith(sending: false, problem: AiProblem.unavailable);
    }
  }
}

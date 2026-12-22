import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'app_shell.dart';
import '../features/compatibility/presentation/pages/compatibility_page.dart';
import '../features/consultation/domain/consultation.dart';
import '../features/consultation/presentation/book_consultation_page.dart';
import '../features/consultation/presentation/consultation_page.dart';
import '../features/consultation/presentation/my_consultations_page.dart';
import '../features/dosha/presentation/pages/dosha_page.dart';
import '../features/festivals/domain/entities/calendar_observance.dart';
import '../features/festivals/guide/presentation/pages/puja_guide_page.dart';
import '../features/festivals/presentation/pages/festival_calendar_page.dart';
import '../features/angan/presentation/angan_page.dart';
import '../features/games/presentation/tara_path_page.dart';
import '../features/gochar/presentation/pages/gochar_page.dart';
import '../features/muhurat/presentation/pages/muhurat_page.dart';
import '../features/muhurat/presentation/pages/muhurat_wizard_page.dart';
import '../features/numerology/presentation/numerology_page.dart';
import '../features/reminders/presentation/pages/reminder_settings_page.dart';
import '../features/ai_astrologer/presentation/ai_chat_page.dart';
import '../features/ai_astrologer/presentation/ai_guides_page.dart';
import '../features/circles/presentation/circle_sheets.dart';
import '../features/circles/presentation/circles_page.dart';
import '../features/circles/presentation/friend_page.dart';
import '../features/baby_names/baby_names_page.dart';
import '../features/strength/strength_page.dart';
import '../features/varshphal/varshphal_page.dart';
import '../features/kp/kp_page.dart';
import '../features/rashifal/presentation/rashifal_page.dart';
import '../features/horoscope/presentation/pages/week_ahead_page.dart';
import '../features/panchang/presentation/pages/plan_days_page.dart';
import '../features/remedies/presentation/remedies_page.dart';

import '../features/astrology/presentation/pages/kundali_loader_page.dart';
import '../features/auth/presentation/pages/account_page.dart';
import '../features/auth/presentation/pages/new_password_page.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/membership/domain/membership.dart';
import '../features/membership/presentation/pages/paywall_page.dart';
import '../features/birth_profile/presentation/pages/birth_profile_page.dart';
import '../features/birth_profile/presentation/pages/saved_profiles_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/onboarding/presentation/pages/language_preference_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/vastu/presentation/pages/vastu_tip_page.dart';
import '../features/vastu/presentation/pages/vastu_entry_analysis_page.dart';
import '../features/vastu/presentation/pages/vastu_compass_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plan_editor_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plan_result_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plans_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/pandit/domain/pandit.dart';
import '../features/pandit/presentation/admin/admin_pandits_page.dart';
import '../features/pandit/presentation/book_pandit_page.dart';
import '../features/pandit/presentation/find_pandit_page.dart';
import '../features/pandit/presentation/live_vidhi_page.dart';
import '../features/pandit/presentation/my_pandit_bookings_page.dart';
import '../features/pandit/presentation/partner/partner_join_page.dart';
import '../features/pandit/presentation/partner/partner_portal_page.dart';
import '../features/pandit/presentation/pandit_hub_page.dart';
import '../features/today_widget/add_widget_page.dart';
import '../pooja/family/family_date_page.dart';
import '../pooja/family/family_page.dart';
import '../features/help/help_page.dart';
import '../features/pandit/presentation/partner/partner_widgets.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    redirect: (context, state) {
      // Deep links like rvastrovastu://reset-password land here.
      // Send them home; app.dart opens New password when the link is valid.
      if (state.uri.scheme == 'rvastrovastu') return '/';
      return null;
    },
    initialLocation: '/splash',

    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/kundali',
                builder: (context, state) => const KundaliLoaderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/festivals',
                builder: (context, state) => const FestivalCalendarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vastu',
                builder: (context, state) => const VastuTipPage(),
                routes: [
                  GoRoute(
                    path: 'entrance',
                    builder: (context, state) => const VastuEntryAnalysisPage(),
                  ),
                  GoRoute(
                    path: 'compass',
                    builder: (context, state) => const VastuCompassPage(),
                  ),
                  GoRoute(
                    path: 'plans',
                    builder: (context, state) => const VastuPlansPage(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) =>
                            const VastuPlanEditorPage(),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => VastuPlanResultPage(
                          layoutId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) => VastuPlanEditorPage(
                              layoutId: state.pathParameters['id'],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Book a Pandit, with Talk to a Pandit (the consultations that
          // were the Consult tab) inside it.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pandit',
                // Old links (emails, bookmarks) carried the search here.
                redirect: (context, state) {
                  final q = state.uri.queryParameters;
                  if (state.uri.path == '/pandit' &&
                      (q.containsKey('pooja') || q.containsKey('zip'))) {
                    return Uri(
                      path: '/pandit/find',
                      queryParameters: q,
                    ).toString();
                  }
                  return null;
                },
                builder: (context, state) => const PanditHubPage(),
                routes: [
                  GoRoute(
                    path: 'find',
                    builder: (context, state) {
                      final q = state.uri.queryParameters;
                      return FindPanditPage(
                        key: ValueKey('${q['pooja']}${q['zip']}${q['mode']}'),
                        initialZip: q['zip'],
                        initialPooja: Pooja.byName(q['pooja']),
                        initialMode: q['mode'] == null
                            ? null
                            : PanditMode.parse(q['mode']),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'book/:id',
                    builder: (context, state) {
                      final q = state.uri.queryParameters;
                      return BookPanditPage(
                        panditId: state.pathParameters['id']!,
                        pooja: Pooja.byName(q['pooja']) ?? Pooja.satyanarayan,
                        zip: q['zip'] ?? '',
                        mode: PanditMode.parse(q['mode']),
                        match: state.extra is PanditMatch
                            ? state.extra as PanditMatch
                            : null,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'bookings',
                    builder: (context, state) => MyPanditBookingsPage(
                      highlight: state.uri.queryParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: 'vidhi/:id',
                    builder: (context, state) =>
                        LiveVidhiPage(bookingId: state.pathParameters['id']!),
                  ),
                ],
              ),
              GoRoute(
                path: '/consult',
                // Old links with a topic go straight to the house form.
                redirect: (context, state) =>
                    state.uri.path == '/consult' &&
                        state.uri.queryParameters.containsKey('topic')
                    ? Uri(
                        path: houseConsultPath,
                        queryParameters: state.uri.queryParameters,
                      ).toString()
                    : null,
                builder: (context, state) => const BookConsultationPage(),
                routes: [
                  GoRoute(
                    path: 'house',
                    builder: (context, state) {
                      final topic = state.uri.queryParameters['topic'];
                      return ConsultationPage(
                        // A new topic from a link starts a fresh form.
                        key: ValueKey(topic),
                        initialTopic: ConsultationTopic.values
                            .asNameMap()[topic],
                      );
                    },
                  ),
                  GoRoute(
                    path: 'bookings',
                    builder: (context, state) => const MyConsultationsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: '/splash',
        builder: (context, state) {
          return const SplashPage();
        },
      ),

      GoRoute(
        path: '/language',
        builder: (context, state) {
          return const LanguagePreferencePage();
        },
      ),

      GoRoute(
        path: '/onboarding',
        builder: (context, state) {
          return const OnboardingPage();
        },
      ),

      GoRoute(
        path: '/auth',
        builder: (context, state) {
          return const AuthPage();
        },
      ),

      GoRoute(
        path: '/birth-profile',
        builder: (context, state) {
          final isEditing = state.uri.queryParameters['edit'] == 'true';
          final profileId = state.uri.queryParameters['id'];

          return BirthProfilePage(isEditing: isEditing, profileId: profileId);
        },
      ),
      GoRoute(
        path: '/saved-profiles',
        builder: (context, state) {
          return const SavedProfilesPage();
        },
      ),

      GoRoute(
        path: '/reminders',
        builder: (context, state) => const ReminderSettingsPage(),
      ),
      GoRoute(
        path: '/puja-guide/:id',
        redirect: (context, state) =>
            ObservanceId.values.asNameMap().containsKey(
              state.pathParameters['id'],
            )
            ? null
            : '/festivals',
        builder: (context, state) => PujaGuidePage(
          id: ObservanceId.values.byName(state.pathParameters['id']!),
          date: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
        ),
      ),
      GoRoute(path: '/kp', builder: (context, state) => const KpPage()),
      GoRoute(
        path: '/varshphal',
        builder: (context, state) => const VarshphalPage(),
      ),
      GoRoute(
        path: '/strength',
        builder: (context, state) => const StrengthPage(),
      ),
      GoRoute(
        path: '/baby-names',
        builder: (context, state) => const BabyNamesPage(),
      ),
      GoRoute(
        path: '/add-widget',
        builder: (context, state) => const AddWidgetPage(),
      ),
      GoRoute(
        path: '/ask',
        builder: (context, state) => AiChatPage(
          question: state.uri.queryParameters['q'],
          guide: state.uri.queryParameters['guide'],
        ),
      ),
      GoRoute(
        path: '/guides',
        builder: (context, state) => const AiGuidesPage(),
      ),
      GoRoute(
        path: '/circles',
        builder: (context, state) => const CirclesPage(),
      ),
      // Family dates (shraddh, tithi birthdays, samskaras), shared with the
      // iOS pooja app and synced with the account.
      GoRoute(path: '/help', builder: (context, state) => const HelpPage()),
      GoRoute(
        path: '/family',
        builder: (context, state) => const FamilyPage(showMembers: false),
      ),
      GoRoute(
        path: '/family/date',
        builder: (context, state) => const FamilyDatePage(),
      ),
      GoRoute(
        path: '/circles/rules',
        builder: (context, state) => const CircleRulesPage(),
      ),
      GoRoute(
        path: '/circles/friend/:id',
        builder: (context, state) => FriendPage(
          userId: state.pathParameters['id']!,
          name: state.uri.queryParameters['name'] ?? '',
        ),
      ),
      GoRoute(
        path: '/join',
        builder: (context, state) => const JoinCirclePage(),
      ),
      GoRoute(
        // The invite link: rvastrovastu.com/app/#/join/CODE
        path: '/join/:code',
        builder: (context, state) =>
            JoinCirclePage(code: state.pathParameters['code']),
      ),
      GoRoute(
        path: '/week-ahead',
        builder: (context, state) => WeekAheadPage(
          days: state.uri.queryParameters['days'] == '5' ? 5 : 7,
        ),
      ),
      GoRoute(
        path: '/past-days',
        builder: (context, state) => const PastDaysPage(),
      ),
      GoRoute(
        path: '/tara-path',
        builder: (context, state) => const TaraPathPage(),
      ),
      GoRoute(
        path: '/angan',
        builder: (context, state) => const AnganPage(),
      ),
      GoRoute(
        path: '/muhurat-finder',
        builder: (context, state) => const MuhuratWizardPage(),
      ),
      GoRoute(
        path: '/plan-days',
        builder: (context, state) =>
            PlanDaysPage(forYou: state.uri.queryParameters['view'] != 'today'),
      ),
      GoRoute(
        path: '/rashifal',
        builder: (context, state) => const RashifalPage(),
      ),
      GoRoute(path: '/gochar', builder: (context, state) => const GocharPage()),
      GoRoute(
        path: '/numerology',
        builder: (context, state) => const NumerologyPage(),
      ),
      GoRoute(
        path: '/remedies',
        builder: (context, state) => const RemediesPage(),
      ),
      GoRoute(path: '/dosha', builder: (context, state) => const DoshaPage()),
      GoRoute(
        path: '/muhurat',
        // ?section=abhijit|rahuKaal|choghadiya|hora opens at that part.
        builder: (context, state) =>
            MuhuratPage(section: state.uri.queryParameters['section']),
      ),

      // Daily Timing was merged into the Muhurat planner.
      GoRoute(path: '/daily-timing', redirect: (context, state) => '/muhurat'),

      GoRoute(
        path: '/compatibility',
        builder: (context, state) {
          return const CompatibilityPage();
        },
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => AccountPage(
          next: state.uri.queryParameters['next'],
          mode: state.uri.queryParameters['mode'],
          partnerTab: state.uri.queryParameters['tab'] == 'partner',
        ),
      ),
      // The pandits' own side (separate sign-in).
      GoRoute(
        path: '/partner',
        builder: (context, state) => PartnerPortalPage(
          booking: state.uri.queryParameters['booking'],
          payoutsReturn: state.uri.queryParameters['payouts'] == 'done',
        ),
        routes: [
          GoRoute(
            path: 'login',
            builder: (context, state) => PartnerLoginPage(
              next: state.uri.queryParameters['next'],
              create: state.uri.queryParameters['mode'] == 'create',
            ),
          ),
          GoRoute(
            path: 'join',
            builder: (context, state) => PartnerJoinPage(
              identityReturn: state.uri.queryParameters['identity'] == 'done',
            ),
          ),
          GoRoute(
            path: 'vidhi/:id',
            builder: (context, state) => LiveVidhiPage(
              bookingId: state.pathParameters['id']!,
              asPandit: true,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/admin/pandits',
        builder: (context, state) => const AdminPanditsPage(),
      ),
      GoRoute(
        path: '/account/new-password',
        builder: (context, state) => const NewPasswordPage(),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) {
          final name = state.uri.queryParameters['feature'];
          return PaywallPage(
            highlight: PremiumFeature.values
                .where((f) => f.name == name)
                .firstOrNull,
          );
        },
      ),
    ],
  );
}

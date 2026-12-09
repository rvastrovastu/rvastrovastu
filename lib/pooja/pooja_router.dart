import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/pages/account_page.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/auth/presentation/pages/new_password_page.dart';
import '../features/festivals/domain/entities/calendar_observance.dart';
import '../features/festivals/guide/presentation/pages/puja_guide_page.dart';
import '../features/festivals/presentation/pages/festival_calendar_page.dart';
import '../features/membership/domain/membership.dart';
import '../features/membership/presentation/pages/paywall_page.dart';
import '../features/muhurat/presentation/pages/muhurat_page.dart';
import '../features/onboarding/presentation/pages/language_preference_page.dart';
import '../features/pandit/domain/pandit.dart';
import '../features/pandit/presentation/admin/admin_pandits_page.dart';
import '../features/pandit/presentation/book_pandit_page.dart';
import '../features/pandit/presentation/find_pandit_page.dart';
import '../features/pandit/presentation/live_vidhi_page.dart';
import '../features/pandit/presentation/my_pandit_bookings_page.dart';
import '../features/pandit/presentation/pandit_hub_page.dart';
import '../features/pandit/presentation/partner/partner_join_page.dart';
import '../features/pandit/presentation/partner/partner_portal_page.dart';
import '../features/pandit/presentation/partner/partner_widgets.dart';
import '../features/reminders/presentation/pages/reminder_settings_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plan_editor_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plan_result_page.dart';
import '../features/vastu/layout/presentation/pages/vastu_plans_page.dart';
import '../features/vastu/presentation/pages/vastu_compass_page.dart';
import '../features/vastu/presentation/pages/vastu_entry_analysis_page.dart';
import '../features/vastu/presentation/pages/vastu_tip_page.dart';
import 'family/family_date_page.dart';
import 'family/family_member_page.dart';
import 'family/family_page.dart';
import 'pooja_shell.dart';
import 'sadhana/japa_page.dart';
import 'sky/sky_widgets.dart';
import 'today/pooja_today_page.dart';
import 'welcome/pooja_welcome_page.dart';

/// Routes of the App Store pooja app. Only screens without charts,
/// horoscopes or readings are here, so the rest of the code base is never
/// reached (and is left out of the build by the compiler). Any other link
/// opens Today.
class PoojaRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      // rvastrovastu://login-callback and reset links: app.dart handles
      // the session; land on Today.
      if (state.uri.scheme == 'rvastrovastu') return '/';
      if (state.uri.path == '/') return '/home';
      return null;
    },
    onException: (context, state, router) => router.go('/home'),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            PoojaShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const PoojaTodayPage(),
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
                path: '/pandit',
                builder: (context, state) => const PanditHubPage(),
                routes: [
                  GoRoute(
                    path: 'find',
                    builder: (context, state) {
                      final q = state.uri.queryParameters;
                      return FindPanditPage(
                        key: ValueKey('${q['pooja']}${q['zip']}${q['mode']}'),
                        initialZip: q['zip'],
                        initialPooja: _offered(q['pooja']),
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
                        pooja: _offered(q['pooja']) ?? Pooja.satyanarayan,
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/family',
                builder: (context, state) => const FamilyPage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguagePreferencePage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const PoojaWelcomePage(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthPage()),
      GoRoute(
        path: '/family/member',
        builder: (context, state) =>
            FamilyMemberPage(id: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: '/family/date',
        builder: (context, state) => const FamilyDatePage(),
      ),
      // Shared screens send people here to add a place (the calendar when
      // location is off): adding a family member saves the family's city.
      GoRoute(
        path: '/birth-profile',
        builder: (context, state) => const FamilyMemberPage(),
      ),
      GoRoute(path: '/japa', builder: (context, state) => const JapaPage()),
      GoRoute(path: '/sky', builder: (context, state) => const SkyPage()),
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
      GoRoute(
        path: '/muhurat',
        builder: (context, state) =>
            MuhuratPage(section: state.uri.queryParameters['section']),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => AccountPage(
          next: state.uri.queryParameters['next'],
          mode: state.uri.queryParameters['mode'],
          partnerTab: state.uri.queryParameters['tab'] == 'partner',
        ),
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
    ],
  );

  /// A pooja from a link, only if this app offers it.
  static Pooja? _offered(String? name) {
    final pooja = Pooja.byName(name);
    return Pooja.offered.contains(pooja) ? pooja : null;
  }
}

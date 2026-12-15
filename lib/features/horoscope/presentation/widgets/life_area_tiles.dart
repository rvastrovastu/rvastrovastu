import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/daily_horoscope.dart';
import '../providers/daily_horoscope_provider.dart';

/// Relationships and career today, side by side: the outlook word and one
/// line each, from today's horoscope. Relationships opens marriage
/// compatibility; career opens the full horoscope. Hidden until the
/// horoscope is ready.
class LifeAreaTiles extends ConsumerWidget {
  const LifeAreaTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(dailyHoroscopeProvider).value;
    if (horoscope == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    AreaReading? find(HoroscopeArea area) {
      for (final reading in horoscope.areas) {
        if (reading.area == area) return reading;
      }
      return null;
    }

    final love = find(HoroscopeArea.love);
    final career = find(HoroscopeArea.career);
    if (love == null || career == null) return const SizedBox.shrink();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              icon: Icons.favorite_rounded,
              tint: const Color(0xFFF29AB8),
              title: l10n.homeRelationships,
              outlook: love.outlook,
              line: l10n.horoscopeLoveLine('h${love.chandraHouse}'),
              onTap: () => context.push('/compatibility'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(
              icon: Icons.work_rounded,
              tint: const Color(0xFF8EC9FF),
              title: l10n.homeCareer,
              outlook: career.outlook,
              line: l10n.horoscopeCareerLine('h${career.chandraHouse}'),
              onTap: () => context.push('/rashifal'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String title;
  final Outlook outlook;
  final String line;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.tint,
    required this.title,
    required this.outlook,
    required this.line,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final outlookColor = switch (outlook) {
      Outlook.good => AppColors.success,
      Outlook.steady => AppColors.primaryLight,
      Outlook.careful => const Color(0xFFFF9C8A),
    };

    return Material(
      color: tint.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: tint.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: tint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.horoscopeOutlook(outlook.name),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: outlookColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                line,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

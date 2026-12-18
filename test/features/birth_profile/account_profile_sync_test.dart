import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/repositories/birth_profile_repository.dart';
import 'package:rv_astro_vastu/features/birth_profile/domain/entities/birth_location.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';

/// A device with no profiles whose account has one saved from another phone.
class _CloudRepo extends BirthProfileRepository {
  final List<BirthProfileModel> onDevice = [];
  int syncs = 0;

  @override
  Future<void> syncWithAccount() async {
    syncs++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (onDevice.isEmpty) onDevice.add(_profile());
  }

  @override
  Future<List<BirthProfileModel>> getProfiles() async => List.of(onDevice);

  @override
  Future<BirthProfileModel?> getActiveProfile() async =>
      onDevice.isEmpty ? null : onDevice.first;
}

BirthProfileModel _profile() {
  final now = DateTime(2026, 12, 1);
  return BirthProfileModel(
    id: 'p1',
    name: 'Ritesh',
    gender: 'Male',
    relationship: 'Self',
    dateOfBirth: DateTime(1988, 4, 12),
    birthTime: '06:30',
    location: const BirthLocation(
      city: 'Dallas',
      state: 'Texas',
      country: 'USA',
      latitude: 32.7767,
      longitude: -96.797,
      timezone: 'America/Chicago',
    ),
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test(
    'after sign-in the saved profile shows without creating it again',
    () async {
      final repo = _CloudRepo();
      final container = ProviderContainer(
        overrides: [birthProfileRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      // Today is already open, showing no profile.
      container.listen(birthProfileProvider, (_, _) {});
      container.listen(birthProfilesProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);
      expect(container.read(birthProfileProvider), isNull);

      // Sign-in and the restored session both ask: one sync, then refresh.
      final sync = container.read(accountProfileSyncProvider);
      await Future.wait([sync(), sync()]);

      expect(repo.syncs, 1);
      expect(container.read(birthProfileProvider)?.name, 'Ritesh');
      expect(container.read(birthProfilesProvider), hasLength(1));
    },
  );
}

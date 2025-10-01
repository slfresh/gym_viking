import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  test('ProfileRepository mock returns expected profile', () async {
    final repository = _MockProfileRepository();
    const profile = ProfileUser(id: 'id', email: 'user@example.com');
    when(repository.getProfile).thenAnswer((_) async => profile);

    final result = await repository.getProfile();

    expect(result, equals(profile));
  });
}

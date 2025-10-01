import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';

void main() {
  test('copyWith updates displayName and avatarUrl', () {
    const user = ProfileUser(id: '1', email: 'user@example.com');

    final updated = user.copyWith(
      displayName: 'Viking',
      avatarUrl: 'avatar.png',
    );

    expect(updated.displayName, 'Viking');
    expect(updated.avatarUrl, 'avatar.png');
    expect(updated.id, user.id);
    expect(updated.email, user.email);
  });

  test('equatable supports value comparison', () {
    const a = ProfileUser(id: '1', email: 'user@example.com');
    const b = ProfileUser(id: '1', email: 'user@example.com');

    expect(a, equals(b));
  });

  test('copyWith preserves existing fields when arguments are null', () {
    const user = ProfileUser(
      id: '1',
      email: 'user@example.com',
      displayName: 'Existing',
      avatarUrl: 'avatar.png',
    );

    final updated = user.copyWith();

    expect(updated.displayName, 'Existing');
    expect(updated.avatarUrl, 'avatar.png');
    expect(updated.id, user.id);
    expect(updated.email, user.email);
  });
}

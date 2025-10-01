import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/application/profile_controller.dart';
import 'package:gymviking/src/features/profile/application/providers.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';
import 'package:gymviking/src/features/profile/presentation/profile_view.dart';

class _FakeProfileNotifier extends ProfileController {
  _FakeProfileNotifier(this._state);

  final ProfileState _state;

  @override
  Future<ProfileState> build() async => _state;
}

void main() {
  testWidgets('shows loading indicator while loading', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        overrides: [],
        child: MaterialApp(home: ProfileView()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders profile details', (tester) async {
    const profile = ProfileUser(
      id: '1',
      email: 'user@example.com',
      displayName: 'slfresh',
    );
    final container = ProviderContainer(
      overrides: [
        profileControllerProvider.overrideWith(
          () => _FakeProfileNotifier(
            ProfileState(profile: profile, workoutsCount: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProfileView()),
      ),
    );
    await tester.pump();

    expect(find.text('slfresh'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
  });
}

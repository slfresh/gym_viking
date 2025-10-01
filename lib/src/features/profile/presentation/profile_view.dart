import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/features/profile/application/profile_controller.dart';
import 'package:gymviking/src/features/profile/application/providers.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateValue = ref.watch(profileControllerProvider);

    return stateValue.when(
      loading: () => const _ProfileScaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => _ProfileScaffold(
        body: Center(
          child: Text(
            'Something went wrong\n${error.toString()}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      data: (state) => _ProfileScaffold(
        onRefresh: () =>
            ref.read(profileControllerProvider.notifier).refreshProfile(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProfileHeader(state: state),
              const SizedBox(height: 24),
              _MetricsSection(state: state),
              const SizedBox(height: 24),
              const _DashboardSection(),
              const SizedBox(height: 24),
              _WorkoutsSection(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileScaffold extends StatelessWidget {
  const _ProfileScaffold({required this.body, this.onRefresh});

  final Widget body;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: onRefresh),
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: body,
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final profile = state.profile;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 40,
          backgroundImage: profile?.avatarUrl != null
              ? NetworkImage(profile!.avatarUrl!)
              : null,
          child: profile?.avatarUrl == null
              ? Builder(
                  builder: (_) {
                    final base = (profile?.displayName ?? profile?.email ?? '')
                        .trim();
                    final initial =
                        (base.isNotEmpty ? base.characters.first : '?')
                            .toUpperCase();
                    return Text(
                      initial,
                      style: Theme.of(context).textTheme.headlineSmall,
                    );
                  },
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile?.displayName ?? profile?.email ?? 'Guest',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                profile?.email ?? '',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricsSection extends StatelessWidget {
  const _MetricsSection({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('0 hours this week', style: TextStyle(fontSize: 18)),
            Text('Last 3 months'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(child: Text('Workout Chart Placeholder')),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MetricChip(label: 'Duration', selected: true),
            _MetricChip(label: 'Volume'),
            _MetricChip(label: 'Reps'),
          ],
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {},
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.query_stats, 'Statistics'),
      (Icons.fitness_center, 'Exercises'),
      (Icons.straighten, 'Measures'),
      (Icons.calendar_today, 'Calendar'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dashboard', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 3,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(item.$1),
              label: Text(item.$2),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerLeft,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WorkoutsSection extends StatelessWidget {
  const _WorkoutsSection({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    if (state.recentWorkouts.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Workouts', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          const Text('No workouts logged yet.'),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Workouts', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        for (final workout in state.recentWorkouts)
          ListTile(
            leading: workout.avatarUrl != null
                ? CircleAvatar(
                    backgroundImage: NetworkImage(workout.avatarUrl!),
                  )
                : const CircleAvatar(child: Icon(Icons.fitness_center)),
            title: Text(workout.title),
            subtitle: Text('${workout.date.toLocal()}'),
          ),
      ],
    );
  }
}

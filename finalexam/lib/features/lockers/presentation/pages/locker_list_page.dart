import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/locker.dart';
import '../cubit/locker_cubit.dart';
import '../cubit/locker_state.dart';
import '../widgets/locker_tile.dart';

class LockerListPage extends StatelessWidget {
  const LockerListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current.error != null && previous.error != current.error,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.error!)));
      },
      builder: (context, authState) {
        final user = authState.user;
        if (user == null) return const SizedBox.shrink();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Campus lockers'),
            actions: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: authState.isLoading
                    ? null
                    : () => context.read<AuthCubit>().logout(),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: BlocBuilder<LockerCubit, LockerState>(
              builder: (context, state) {
                if (state is LockerLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final List<Locker> lockers = state is LockerLoaded
                    ? state.lockers
                    : state is LockerError
                    ? state.lockers
                    : [];
                final isSaving = state is LockerLoaded && state.isSaving;
                final holdsLocker = lockers.any(
                  (locker) => locker.bookedBy == user.id,
                );
                final cubit = context.read<LockerCubit>();

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.email,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                holdsLocker
                                    ? 'You hold a locker. Release it before booking another.'
                                    : 'Choose an available locker. You can hold one at a time.',
                              ),
                            ],
                          ),
                        ),
                        if (isSaving) const LinearProgressIndicator(),
                        if (state is LockerError)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.message,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                                TextButton(
                                  onPressed: cubit.loadLockers,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: lockers.isEmpty
                              ? Center(
                                  child: Text(
                                    state is LockerError
                                        ? 'Lockers could not be displayed.'
                                        : 'No lockers are available on campus yet.',
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    20,
                                    20,
                                  ),
                                  itemCount: lockers.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final locker = lockers[index];
                                    return LockerTile(
                                      key: ValueKey(locker.id),
                                      locker: locker,
                                      userId: user.id,
                                      canBook: !holdsLocker,
                                      isSaving: isSaving || authState.isLoading,
                                      onBook: () =>
                                          cubit.book(locker.id, user.id),
                                      onRelease: () =>
                                          cubit.release(locker.id, user.id),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

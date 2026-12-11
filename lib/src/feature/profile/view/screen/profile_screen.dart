import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/profile/cubit/profile_cubit.dart';
import 'package:e_commerce_elect/src/feature/profile/cubit/profile_state.dart';
import 'package:e_commerce_elect/src/feature/profile/data/data_profile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(DataProfile())..postProfileData(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Account'),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  await Cash.clearSession();
                  if (context.mounted) Navigator.pop(context);
                } catch (_) {
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not sign out. Please try again.'),
                      ),
                    );
                }
              },
              child: const Text('Sign out'),
            ),
          ],
        ),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileError)
              return StoreMessage(
                icon: Icons.cloud_off,
                title: 'Account unavailable',
                detail: state.errorMessage,
                onRetry: context.read<ProfileCubit>().postProfileData,
              );
            if (state is! ProfileSuccess)
              return const Center(child: CircularProgressIndicator());
            final user = state.profileModel.profileUserModel;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: SizedBox.square(
                    dimension: 88,
                    child: ClipOval(child: StoreImage(user.profileImage)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 28),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.mail_outline),
                        title: const Text('Email'),
                        subtitle: Text(user.email),
                      ),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: const Text('Phone'),
                        subtitle: Text(user.phone),
                      ),
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('National ID'),
                        subtitle: Text(user.nationalId),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

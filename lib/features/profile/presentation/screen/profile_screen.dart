import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_cubit.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_state.dart';
import 'package:nova_store/features/profile/presentation/screen/change_profile_screen.dart';
import 'package:nova_store/features/profile/presentation/screen/edit_profile_screen.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = NovaColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile'), centerTitle: true),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          final messenger = ScaffoldMessenger.of(context);
          if (state is ProfileSuccessState) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.inStock,
              ),
            );
          } else if (state is ProfileErrorState) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: scheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileUnauthorizedState) {
            return Center(
              child: Padding(
                padding: AppSpacing.page,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 56,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Please sign in to view your profile',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: 180,
                      child: ElevatedButton(
                        onPressed: () async {
                          await Navigator.pushNamed(context, RouteName.login);
                          if (context.mounted) {
                            context.read<ProfileCubit>().load();
                          }
                        },
                        child: const Text('Sign In'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is ProfileInitialState) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = context.read<ProfileCubit>().user;
          return _ProfileViewBody(user: user);
        },
      ),
    );
  }
}

class _ProfileViewBody extends StatelessWidget {
  final UserEntity user;
  const _ProfileViewBody({required this.user});

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final auth = context.read<AuthCubit>();
    final cart = context.read<CartCubit>();
    final wishlist = context.read<WishlistCubit>();
    await auth.logout();
    cart.reset();
    wishlist.reset();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final name = (user.name != null && user.name!.trim().isNotEmpty)
        ? user.name!.trim()
        : 'User';
    final email = user.email ?? '';
    final phone = (user.phone != null && user.phone!.trim().isNotEmpty)
        ? user.phone!.trim()
        : 'No phone number added';

    final initial = name.isNotEmpty
        ? name[0].toUpperCase()
        : (email.isNotEmpty ? email[0].toUpperCase() : '?');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: AppRadius.card,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  phone,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(email, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('PERSONAL INFORMATION', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: AppRadius.card,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text('Name', style: theme.textTheme.bodySmall),
                  subtitle: Text(name, style: theme.textTheme.titleMedium),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text('Phone Number', style: theme.textTheme.bodySmall),
                  subtitle: Text(phone, style: theme.textTheme.titleMedium),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text('Email Address', style: theme.textTheme.bodySmall),
                  subtitle: Text(
                    email.isNotEmpty ? email : 'Not set',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('ACCOUNT SETTINGS', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: AppRadius.card,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('My Orders'),
                  subtitle: const Text('View your order history'),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () => Navigator.pushNamed(context, RouteName.orders),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Change Profile Data'),
                  subtitle: const Text('Update name, phone, or email'),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ProfileCubit>(),
                        child: const EditProfileScreen(),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change Password'),
                  subtitle: const Text('Update your security password'),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ProfileCubit>(),
                        child: const ChangePasswordScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error, width: 1.2),
            ),
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: const Text('Sign Out'),
            onPressed: () => _logout(context),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/auth/presentation/widgets/auth_button_widget.dart';
import 'package:nova_store/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_cubit.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_state.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = NovaColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Change password'), centerTitle: true),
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
            Navigator.pop(context);
          } else if (state is ProfileErrorState) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    isPassword: true,
                    label: 'Current password',
                    hint: 'Enter your current password',
                    controller: _current,
                    validator: (v) => v == null || v.isEmpty
                        ? 'Please enter your current password'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    isPassword: true,
                    label: 'New password',
                    hint: 'Enter your new password',
                    controller: _new,
                    validator: (v) => v == null || v.length < 6
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    isPassword: true,
                    label: 'Confirm new password',
                    hint: 'Confirm your new password',
                    controller: _confirm,
                    validator: (v) =>
                        v != _new.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AuthButtonWidget(
                    text: 'Update password',
                    isLoading: state is ProfileSavingState,
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      context.read<ProfileCubit>().changePassword(
                        currentPassword: _current.text,
                        newPassword: _new.text,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

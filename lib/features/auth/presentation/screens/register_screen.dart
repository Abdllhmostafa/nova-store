import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/constants/app_assets.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';
import 'package:nova_store/features/auth/presentation/widgets/auth_button_widget.dart';
import 'package:nova_store/features/auth/presentation/widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _rePasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _rePasswordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          AppAssets.novaLogoBannerTransparent,
          height: 24,
          fit: BoxFit.contain,
          color: scheme.onSurface,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: AppSpacing.page,
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is SuccessState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: NovaColors.of(context).inStock,
                      ),
                    );
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      RouteName.layout,
                      (route) => false,
                    );
                  } else if (state is ErrorState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage),
                        backgroundColor: scheme.error,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      Text('CREATE ACCOUNT', style: theme.textTheme.displaySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Join Nova Store to track your bag and wishlist',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      CustomTextField(
                        label: 'Name',
                        hint: 'Enter your name',
                        controller: _nameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          if (value.trim().length < 3) {
                            return 'Name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Email',
                        hint: 'Enter your email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          final emailValid = RegExp(
                            r"^[\w.+-]+@[\w-]+(\.[\w-]+)+$",
                          ).hasMatch(value.trim());
                          if (!emailValid) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        isPassword: true,
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _passwordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        isPassword: true,
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        controller: _rePasswordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please re-enter your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Phone',
                        hint: '01012345678',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your phone number';
                          }
                          final phoneValid = RegExp(
                            r'^01[0-2,5]\d{8}$',
                          ).hasMatch(value.trim());
                          if (!phoneValid) {
                            return 'Please enter a valid Egyptian phone number (e.g. 01012345678)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AuthButtonWidget(
                        text: 'Create Account',
                        isLoading: state is LoadingState,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final requestEntity = RegisterRequestEntity(
                              name: _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              password: _passwordController.text,
                              rePassword: _rePasswordController.text,
                              phone: _phoneController.text.trim(),
                            );

                            context.read<AuthCubit>().register(requestEntity);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

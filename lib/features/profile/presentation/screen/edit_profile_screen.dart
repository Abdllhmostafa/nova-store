import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/features/auth/presentation/widgets/auth_button_widget.dart';
import 'package:nova_store/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_cubit.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().user;
    _name = TextEditingController(text: user.name ?? '');
    _email = TextEditingController(text: user.email ?? '');
    _phone = TextEditingController(text: user.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ProfileCubit>();
    final currentUser = cubit.user;

    final newName = _name.text.trim();
    final newEmail = _email.text.trim();
    final newPhone = _phone.text.trim();

    // Fields are optional: if unchanged, don't re-send or send null
    final resolvedName = newName.isNotEmpty
        ? newName
        : (currentUser.name ?? '');
    final resolvedEmail = (newEmail.isNotEmpty && newEmail != currentUser.email)
        ? newEmail
        : null;
    final resolvedPhone = newPhone.isNotEmpty ? newPhone : null;

    cubit.updateProfile(
      name: resolvedName,
      email: resolvedEmail,
      phone: resolvedPhone,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Profile Data'),
        centerTitle: true,
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          final messenger = ScaffoldMessenger.of(context);
          if (state is ProfileSuccessState) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is ProfileErrorState) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isSaving = state is ProfileSavingState;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Update your personal information (optional)',
                    style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: 'Name (Optional)',
                    hint: 'Enter your name',
                    controller: _name,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      return v.trim().length < 3
                          ? 'Name must be at least 3 characters'
                          : null;
                    },
                  ),
                  SizedBox(height: 12.h),
                  CustomTextField(
                    label: 'Email (Optional)',
                    hint: 'Enter your email',
                    controller: _email,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final ok = RegExp(
                        r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$',
                      ).hasMatch(v.trim());
                      return ok ? null : 'Please enter a valid email address';
                    },
                  ),
                  SizedBox(height: 12.h),
                  CustomTextField(
                    label: 'Phone (Optional)',
                    hint: '01012345678',
                    controller: _phone,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      return RegExp(r'^01[0-2,5]\d{8}$').hasMatch(v.trim())
                          ? null
                          : 'Please enter a valid Egyptian phone number';
                    },
                  ),
                  SizedBox(height: 24.h),
                  isSaving
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.black),
                        )
                      : AuthButtonWidget(
                          text: 'Save changes',
                          onPressed: _save,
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

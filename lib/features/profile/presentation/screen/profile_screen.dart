import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/routes/route_name.dart';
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('My Profile'),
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
          if (state is ProfileUnauthorizedState) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_off_outlined,
                    size: 64.r,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Please login to view your profile',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 32.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.pushNamed(context, RouteName.login);
                      if (context.mounted) context.read<ProfileCubit>().load();
                    },
                    child: Text('Sign In', style: TextStyle(fontSize: 15.sp)),
                  ),
                ],
              ),
            );
          }
          if (state is ProfileInitialState) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.black),
            );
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
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          // 1. Header Profile Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42.r,
                  backgroundColor: Colors.black,
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 34.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Display Name prominently
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                // Display Phone prominently
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.phone_android, size: 16.r, color: Colors.grey),
                    SizedBox(width: 6.w),
                    Text(
                      phone,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (email.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.email_outlined,
                        size: 15.r,
                        color: Colors.grey,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        email,
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 20.h),

          // 2. Personal Information Display Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0F0F0),
                    child: Icon(Icons.person_outline, color: Colors.black),
                  ),
                  title: Text(
                    'Name',
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                  ),
                  subtitle: Text(
                    name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                Divider(height: 1.h, indent: 16.w, endIndent: 16.w),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0F0F0),
                    child: Icon(Icons.phone_outlined, color: Colors.black),
                  ),
                  title: Text(
                    'Phone Number',
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                  ),
                  subtitle: Text(
                    phone,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                Divider(height: 1.h, indent: 16.w, endIndent: 16.w),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0F0F0),
                    child: Icon(Icons.email_outlined, color: Colors.black),
                  ),
                  title: Text(
                    'Email Address',
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                  ),
                  subtitle: Text(
                    email.isNotEmpty ? email : 'Not set',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),

          // 3. Optional Settings & Actions (Change Data & Change Password)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: Text(
                    'Optional Actions',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                // Optional action 1: Change profile data
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F0FE),
                    child: Icon(Icons.edit_outlined, color: Colors.black),
                  ),
                  title: Text(
                    'Change Profile Data',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Update name, phone, or email (optional)',
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16.r,
                    color: Colors.grey,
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
                Divider(height: 1.h, indent: 16.w, endIndent: 16.w),
                // Optional action 2: Change password
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF3E0),
                    child: Icon(Icons.lock_outline, color: Colors.black),
                  ),
                  title: Text(
                    'Change Password',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Update your security password (optional)',
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16.r,
                    color: Colors.grey,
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

          SizedBox(height: 24.h),

          // 4. Sign Out Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: Size.fromHeight(48.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            icon: Icon(Icons.logout_rounded, size: 20.r),
            label: Text(
              'Sign Out',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            onPressed: () => _logout(context),
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

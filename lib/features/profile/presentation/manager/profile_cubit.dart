import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/profile/domain/use_case/get_profile_use_case.dart';
import 'package:nova_store/features/profile/presentation/manager/profile_state.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileUseCase _getProfile;
  final UpdateProfileUseCase _updateProfile;
  final ChangePasswordUseCase _changePassword;

  ProfileCubit(this._getProfile, this._updateProfile, this._changePassword)
    : super(ProfileInitialState());

  UserEntity user = UserEntity();

  Future<void> load() async {
    final saved = await _getProfile();
    if (saved == null) {
      emit(ProfileUnauthorizedState());
      return;
    }
    user = saved;
    emit(ProfileLoadedState());
  }

  Future<void> updateProfile({
    required String name,
    String? email,
    String? phone,
  }) async {
    emit(ProfileSavingState());
    final result = await _updateProfile(name: name, email: email, phone: phone);
    result.fold(
      ifLeft: (f) => emit(
        f is UnauthorizedFailure
            ? ProfileUnauthorizedState()
            : ProfileErrorState(f.message),
      ),
      ifRight: (updated) {
        user = updated;
        emit(ProfileSuccessState('Profile updated successfully'));
      },
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(ProfileSavingState());
    final result = await _changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    // رسالة السيرفر بتتعرض زي ما هي حتى لو 401، عشان غلط الباسورد
    // الحالي ميبانش كأن الجلسة خلصت
    result.fold(
      ifLeft: (f) => emit(ProfileErrorState(f.message)),
      ifRight: (_) =>
          emit(ProfileSuccessState('Password changed successfully')),
    );
  }
}

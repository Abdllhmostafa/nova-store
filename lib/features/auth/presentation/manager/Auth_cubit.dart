import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/core/helper/secure_storage_helper.dart';
import 'package:nova_store/core/network/session_expiry_notifier.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/usecase/login_use_case.dart';
import 'package:nova_store/features/auth/domain/usecase/register_use_case.dart';
import 'package:nova_store/features/auth/presentation/manager/auth_state.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._loginUseCase, this._registerUseCase) : super(InitialState());

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;

  Future<void> login(String email, String password) async {
    emit(LoadingState());
    final result = await _loginUseCase.call(email: email, password: password);
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (user) async {
        await SecureStorageHelper.saveData(key: 'isLoggedIn', value: 'true');
        getIt<SessionExpiryNotifier>().reset();
        emit(SuccessState(message: user.email ?? ''));
      },
    );
  }

  Future<void> register(RegisterRequestEntity registerRequest) async {
    emit(LoadingState());
    final result = await _registerUseCase.call(registerRequest);
    result.fold(
      ifLeft: (failure) {
        emit(ErrorState(errorMessage: failure.message));
      },
      ifRight: (user) async {
        // شيلنا حفظ isLoggedIn = 'true' هنا لأن الرسالة بتطلب من المستخدم يعمل login بعد التسجيل
        getIt<SessionExpiryNotifier>().reset();
        emit(
          SuccessState(
            message: 'Registered successfully for ${user.email}, please login',
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    await SecureStorageHelper.clearAll();
    getIt<SessionExpiryNotifier>().reset();
    // تصفير حالة الكارت والـ wishlist في الذاكرة عند تسجيل الخروج الصريح
    if (getIt.isRegistered<CartCubit>()) {
      getIt<CartCubit>().reset();
    }
    if (getIt.isRegistered<WishlistCubit>()) {
      getIt<WishlistCubit>().reset();
    }
    emit(InitialState());
  }
}

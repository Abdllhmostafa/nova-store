// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:cloud_functions/cloud_functions.dart' as _i809;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:nova_store/core/di/register_module.dart' as _i413;
import 'package:nova_store/features/auth/data/data_source/auth_local_data_source.dart'
    as _i1056;
import 'package:nova_store/features/auth/data/data_source/auth_remote_data_source.dart'
    as _i260;
import 'package:nova_store/features/auth/data/data_source/auth_remote_data_source_impl.dart'
    as _i1037;
import 'package:nova_store/features/auth/data/repos_imp/auth_repo_imp.dart'
    as _i803;
import 'package:nova_store/features/auth/domain/repos/auth_repo.dart' as _i501;
import 'package:nova_store/features/auth/domain/usecase/login_use_case.dart'
    as _i816;
import 'package:nova_store/features/auth/domain/usecase/logout_use_case.dart'
    as _i35;
import 'package:nova_store/features/auth/domain/usecase/register_use_case.dart'
    as _i126;
import 'package:nova_store/features/auth/presentation/manager/auth_cubit.dart'
    as _i426;
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source.dart'
    as _i963;
import 'package:nova_store/features/cart/data/data_source/cart_remote_data_source_imp.dart'
    as _i182;
import 'package:nova_store/features/cart/data/repo_imp/cart_repo_imp.dart'
    as _i314;
import 'package:nova_store/features/cart/domain/repo/cart_repo.dart' as _i255;
import 'package:nova_store/features/cart/domain/use_case/cart_use_cases.dart'
    as _i33;
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart'
    as _i244;
import 'package:nova_store/features/layout/data/data_source/category_remote_data_source.dart'
    as _i358;
import 'package:nova_store/features/layout/data/data_source/category_remote_data_source_impl.dart'
    as _i772;
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source.dart'
    as _i389;
import 'package:nova_store/features/layout/data/data_source/product_remote_data_source_impl.dart'
    as _i986;
import 'package:nova_store/features/layout/data/repo_impl/category_repo_impl.dart'
    as _i278;
import 'package:nova_store/features/layout/data/repo_impl/products_repo_impl.dart'
    as _i313;
import 'package:nova_store/features/layout/domain/repos/category_repo.dart'
    as _i329;
import 'package:nova_store/features/layout/domain/repos/products_repo.dart'
    as _i435;
import 'package:nova_store/features/layout/domain/use_case/categories_use_case.dart'
    as _i229;
import 'package:nova_store/features/layout/domain/use_case/products_use_case.dart'
    as _i580;
import 'package:nova_store/features/layout/presentation/manager/categories_cubit.dart'
    as _i795;
import 'package:nova_store/features/layout/presentation/manager/home_cubit.dart'
    as _i1030;
import 'package:nova_store/features/orders/data/data_source/orders_remote_data_source.dart'
    as _i172;
import 'package:nova_store/features/orders/data/data_source/orders_remote_data_source_impl.dart'
    as _i940;
import 'package:nova_store/features/orders/data/repo_impl/orders_repo_impl.dart'
    as _i86;
import 'package:nova_store/features/orders/domain/repo/orders_repo.dart'
    as _i429;
import 'package:nova_store/features/orders/domain/use_case/orders_use_cases.dart'
    as _i280;
import 'package:nova_store/features/orders/presentation/manager/checkout_cubit.dart'
    as _i967;
import 'package:nova_store/features/orders/presentation/manager/orders_cubit.dart'
    as _i889;
import 'package:nova_store/features/profile/data/data_source/profile_remote_data_source.dart'
    as _i516;
import 'package:nova_store/features/profile/data/data_source/profile_remote_data_source_imp.dart'
    as _i909;
import 'package:nova_store/features/profile/data/repo_imp/profile_repo_imp.dart'
    as _i259;
import 'package:nova_store/features/profile/domain/repo/profile_repo.dart'
    as _i477;
import 'package:nova_store/features/profile/domain/use_case/get_profile_use_case.dart'
    as _i784;
import 'package:nova_store/features/profile/presentation/manager/profile_cubit.dart'
    as _i16;
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart'
    as _i689;
import 'package:nova_store/features/search/presentation/manager/search_cubit.dart'
    as _i882;
import 'package:nova_store/features/wish_list/data/data_source/wish_List_remote_data_spurce_imp.dart'
    as _i985;
import 'package:nova_store/features/wish_list/data/data_source/wish_list_remotr_data_source.dart'
    as _i57;
import 'package:nova_store/features/wish_list/data/repo_impl/wish_list_repo_impl.dart'
    as _i369;
import 'package:nova_store/features/wish_list/domain/use_case/wish_list_use_case.dart'
    as _i317;
import 'package:nova_store/features/wish_list/domain/wishlist_repo/wishlist_repo.dart'
    as _i607;
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart'
    as _i154;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i689.SearchProductsUseCase>(
      () => _i689.SearchProductsUseCase(),
    );
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i809.FirebaseFunctions>(
      () => registerModule.firebaseFunctions,
    );
    gh.lazySingleton<_i516.ProfileRemoteDataSource>(
      () => _i909.ProfileRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i260.AuthRemoteDataSource>(
      () => _i1037.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i963.CartRemoteDataSource>(
      () => _i182.CartRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.factory<_i882.SearchCubit>(
      () => _i882.SearchCubit(gh<_i689.SearchProductsUseCase>()),
    );
    gh.lazySingleton<_i1056.AuthLocalDataSource>(
      () => _i1056.AuthLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i172.OrdersRemoteDataSource>(
      () => _i940.OrdersRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i809.FirebaseFunctions>(),
      ),
    );
    gh.lazySingleton<_i255.CartRepo>(
      () => _i314.CartRepoImpl(gh<_i963.CartRemoteDataSource>()),
    );
    gh.factory<_i33.GetCartUseCase>(
      () => _i33.GetCartUseCase(gh<_i255.CartRepo>()),
    );
    gh.factory<_i33.AddToCartUseCase>(
      () => _i33.AddToCartUseCase(gh<_i255.CartRepo>()),
    );
    gh.factory<_i33.UpdateCartItemUseCase>(
      () => _i33.UpdateCartItemUseCase(gh<_i255.CartRepo>()),
    );
    gh.factory<_i33.RemoveCartItemUseCase>(
      () => _i33.RemoveCartItemUseCase(gh<_i255.CartRepo>()),
    );
    gh.factory<_i33.ClearCartUseCase>(
      () => _i33.ClearCartUseCase(gh<_i255.CartRepo>()),
    );
    gh.lazySingleton<_i477.ProfileRepo>(
      () => _i259.ProfileRepoImpl(
        gh<_i516.ProfileRemoteDataSource>(),
        gh<_i1056.AuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i389.ProductRemoteDataSource>(
      () => _i986.ProductRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.factory<_i784.GetProfileUseCase>(
      () => _i784.GetProfileUseCase(gh<_i477.ProfileRepo>()),
    );
    gh.factory<_i784.UpdateProfileUseCase>(
      () => _i784.UpdateProfileUseCase(gh<_i477.ProfileRepo>()),
    );
    gh.factory<_i784.ChangePasswordUseCase>(
      () => _i784.ChangePasswordUseCase(gh<_i477.ProfileRepo>()),
    );
    gh.lazySingleton<_i501.AuthRepo>(
      () => _i803.AuthRepoImpl(
        gh<_i260.AuthRemoteDataSource>(),
        gh<_i1056.AuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i358.CategoryRemoteDataSource>(
      () => _i772.CategoryRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i57.WishlistRemoteDataSource>(
      () => _i985.WishlistRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i389.ProductRemoteDataSource>(),
      ),
    );
    gh.factory<_i16.ProfileCubit>(
      () => _i16.ProfileCubit(
        gh<_i784.GetProfileUseCase>(),
        gh<_i784.UpdateProfileUseCase>(),
        gh<_i784.ChangePasswordUseCase>(),
      ),
    );
    gh.lazySingleton<_i429.OrdersRepo>(
      () => _i86.OrdersRepoImpl(gh<_i172.OrdersRemoteDataSource>()),
    );
    gh.lazySingleton<_i435.ProductsRepo>(
      () => _i313.ProductsRepoImpl(gh<_i389.ProductRemoteDataSource>()),
    );
    gh.factory<_i244.CartCubit>(
      () => _i244.CartCubit(
        gh<_i33.GetCartUseCase>(),
        gh<_i33.AddToCartUseCase>(),
        gh<_i33.UpdateCartItemUseCase>(),
        gh<_i33.RemoveCartItemUseCase>(),
        gh<_i33.ClearCartUseCase>(),
      ),
    );
    gh.factory<_i816.LoginUseCase>(
      () => _i816.LoginUseCase(gh<_i501.AuthRepo>()),
    );
    gh.factory<_i35.LogoutUseCase>(
      () => _i35.LogoutUseCase(gh<_i501.AuthRepo>()),
    );
    gh.factory<_i35.ForgotPasswordUseCase>(
      () => _i35.ForgotPasswordUseCase(gh<_i501.AuthRepo>()),
    );
    gh.factory<_i126.RegisterUseCase>(
      () => _i126.RegisterUseCase(gh<_i501.AuthRepo>()),
    );
    gh.lazySingleton<_i329.CategoryRepo>(
      () => _i278.CategoryRepoImpl(
        categoryRemoteDataSource: gh<_i358.CategoryRemoteDataSource>(),
      ),
    );
    gh.factory<_i280.PlaceOrderUseCase>(
      () => _i280.PlaceOrderUseCase(gh<_i429.OrdersRepo>()),
    );
    gh.factory<_i280.GetOrdersUseCase>(
      () => _i280.GetOrdersUseCase(gh<_i429.OrdersRepo>()),
    );
    gh.factory<_i580.GetProductsUseCase>(
      () => _i580.GetProductsUseCase(gh<_i435.ProductsRepo>()),
    );
    gh.lazySingleton<_i607.WishlistRepo>(
      () => _i369.WishlistRepoImpl(gh<_i57.WishlistRemoteDataSource>()),
    );
    gh.factory<_i889.OrdersCubit>(
      () => _i889.OrdersCubit(gh<_i280.GetOrdersUseCase>()),
    );
    gh.factory<_i229.CategoriesUseCase>(
      () => _i229.CategoriesUseCase(gh<_i329.CategoryRepo>()),
    );
    gh.factory<_i1030.HomeCubit>(
      () => _i1030.HomeCubit(gh<_i580.GetProductsUseCase>()),
    );
    gh.factory<_i967.CheckoutCubit>(
      () => _i967.CheckoutCubit(gh<_i280.PlaceOrderUseCase>()),
    );
    gh.factory<_i426.AuthCubit>(
      () => _i426.AuthCubit(
        gh<_i816.LoginUseCase>(),
        gh<_i126.RegisterUseCase>(),
        gh<_i35.LogoutUseCase>(),
        gh<_i35.ForgotPasswordUseCase>(),
      ),
    );
    gh.factory<_i317.GetWishlistUseCase>(
      () => _i317.GetWishlistUseCase(gh<_i607.WishlistRepo>()),
    );
    gh.factory<_i317.AddToWishlistUseCase>(
      () => _i317.AddToWishlistUseCase(gh<_i607.WishlistRepo>()),
    );
    gh.factory<_i317.RemoveFromWishlistUseCase>(
      () => _i317.RemoveFromWishlistUseCase(gh<_i607.WishlistRepo>()),
    );
    gh.factory<_i795.CategoriesCubit>(
      () => _i795.CategoriesCubit(gh<_i229.CategoriesUseCase>()),
    );
    gh.factory<_i154.WishlistCubit>(
      () => _i154.WishlistCubit(
        gh<_i317.GetWishlistUseCase>(),
        gh<_i317.AddToWishlistUseCase>(),
        gh<_i317.RemoveFromWishlistUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i413.RegisterModule {}

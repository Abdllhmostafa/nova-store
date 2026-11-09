import 'package:dart_either/dart_either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/wish_list/domain/use_case/wish_list_use_case.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_state.dart';

@injectable
class WishlistCubit extends Cubit<WishlistState> {
  final GetWishlistUseCase _get;
  final AddToWishlistUseCase _add;
  final RemoveFromWishlistUseCase _remove;

  WishlistCubit(this._get, this._add, this._remove)
    : super(WishlistInitialState());

  Future<void> getWishlist() async {
    // لو القائمة معروضة، منعملش loading عشان القلوب متتومّضش
    if (state is! WishlistSuccessState) emit(WishlistLoadingState());
    _handle(await _get());
  }

  Future<void> toggle(String productId) async {
    final s = state;
    final isFav = s is WishlistSuccessState && s.ids.contains(productId);
    _handle(isFav ? await _remove(productId) : await _add(productId));
  }

  /// نادي عليها عند الـ logout
  void reset() => emit(WishlistInitialState());

  void _handle(Either<Failure, List<ProductEntity>> result) {
    result.fold(
      ifLeft: (f) => emit(
        f is UnauthorizedFailure
            ? WishlistUnauthorizedState()
            : WishlistErrorState(f.message),
      ),
      ifRight: (products) => emit(WishlistSuccessState(products)),
    );
  }
}

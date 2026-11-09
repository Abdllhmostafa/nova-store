import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/layout/domain/use_case/products_use_case.dart';
import 'package:nova_store/features/layout/presentation/manager/home_state.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  final GetProductsUseCase getProductsUseCase;

  List<ProductEntity> _allProducts = [];
  String? _selectedCategoryId;

  HomeCubit(this.getProductsUseCase) : super(HomeInitialState());

  String? get selectedCategoryId => _selectedCategoryId;
  List<ProductEntity> productsByCategory(String categoryId) =>
      _allProducts.where((p) => p.categoryId == categoryId).toList();

  Future<void> getProducts() async {
    emit(HomeLoadingState());
    final result = await getProductsUseCase();
    result.fold(
      ifLeft: (failure) => emit(HomeErrorState(message: failure.message)),
      ifRight: (products) {
        _allProducts = products;
        _emitFiltered();
      },
    );
  }

  void filterByCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    _emitFiltered();
  }

  void clearCategoryFilter() {
    _selectedCategoryId = null;
    _emitFiltered();
  }

  void _emitFiltered() {
    final products = _selectedCategoryId == null
        ? _allProducts
        : _allProducts
              .where((p) => p.categoryId == _selectedCategoryId)
              .toList();
    emit(HomeSuccessState(products: products));
  }

  List<ProductEntity> get allProduct => List.unmodifiable(_allProducts);
}

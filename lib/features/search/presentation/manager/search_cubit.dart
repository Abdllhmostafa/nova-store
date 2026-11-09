import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/domain/entity/products_entity.dart';
import 'package:nova_store/features/search/domain/usecase/search_use_case.dart';
import 'package:nova_store/features/search/presentation/manager/search_state.dart';

@injectable
class SearchCubit extends Cubit<SearchState> {
  final SearchProductsUseCase _searchProducts;
  List<ProductEntity> _products = [];

  SearchCubit(this._searchProducts) : super(SearchInitialState());

  void load(List<ProductEntity> products) => _products = products;

  void search(String query) {
    if (query.trim().isEmpty) {
      emit(SearchInitialState());
      return;
    }
    final results = _searchProducts(_products, query);
    emit(
      results.isEmpty
          ? SearchEmptyState(query.trim())
          : SearchSuccessState(results),
    );
  }
}

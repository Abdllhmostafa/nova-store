import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/features/layout/domain/use_case/categories_use_case.dart';
import 'package:nova_store/features/layout/presentation/manager/categories_state.dart';

@injectable
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this.getCategoriesUseCase) : super(CategoriesInitialState());
  final CategoriesUseCase getCategoriesUseCase;
  void getCategories() async {
    emit(CategoriesLoadingState());
    final result = await getCategoriesUseCase();
    result.fold(
      ifLeft: (failure) {
        emit(CategoriesErrorState(failure.message));
      },
      ifRight: (categories) {
        emit(CategoriesSuccessState(categories));
      },
    );
  }
}

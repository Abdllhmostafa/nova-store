import 'package:injectable/injectable.dart';
import 'package:nova_store/core/services/app_service.dart';
import 'package:nova_store/features/layout/data/data_source/category_remote_data_source.dart';
import 'package:nova_store/features/layout/data/models/category_model.dart';

@LazySingleton(as: CategoryRemoteDataSource)
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final AppService apiService;

  CategoryRemoteDataSourceImpl({required this.apiService});
  @override
  Future<List<CategoryModel>> getCategory() async {
    final response = await apiService.getCategories();
    return response.data;
  }
}

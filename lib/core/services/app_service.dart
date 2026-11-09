import 'package:dio/dio.dart';
import 'package:nova_store/features/auth/data/models/login_models/login_request_model.dart';
import 'package:nova_store/features/auth/data/models/login_models/login_response_model.dart';
import 'package:nova_store/features/auth/data/models/register_model/register_request_model.dart';
import 'package:nova_store/features/auth/data/models/register_model/register_response_model.dart';
import 'package:nova_store/features/cart/data/models/cart_model.dart';
import 'package:nova_store/features/layout/data/models/category_response_model.dart';
import 'package:nova_store/features/layout/data/models/product_response_model.dart';
import 'package:nova_store/features/profile/data/model/profile_model.dart';
import 'package:retrofit/retrofit.dart';
part 'app_service.g.dart';

@RestApi(baseUrl: "https://ecommerce.routemisr.com/api/v1/")
abstract class AppService {
  factory AppService(Dio dio, {String baseUrl}) = _AppService;

  @POST('auth/signin')
  Future<LoginResponseModel> login(@Body() LoginRequestModel request);

  @POST('auth/signup')
  Future<RegisterResponseModel> register(@Body() RegisterRequestModel request);

  @GET('categories')
  Future<CategoryResponseModel> getCategories();

  @GET('products')
  Future<ProductResponseModel> getAllproducts({
    @Query('limit') int limit = 50,
    @Query('page') int page = 1,
  });
  @GET('cart')
  Future<CartResponseModel> getCart();

  @POST('cart')
  Future<void> addToCart(@Body() Map<String, dynamic> body);

  @PUT('cart/{productId}')
  Future<void> updateCartItem(
    @Path('productId') String productId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('cart/{productId}')
  Future<void> removeCartItem(@Path('productId') String productId);

  @DELETE('cart')
  Future<void> clearCart();
  @GET('wishlist')
  Future<ProductResponseModel> getWishlist();

  @POST('wishlist')
  Future<void> addToWishlist(@Body() Map<String, dynamic> body);

  @DELETE('wishlist/{productId}')
  Future<void> removeFromWishlist(@Path('productId') String productId);
  @PUT('users/updateMe/')
  Future<UpdateProfileResponseModel> updateMe(
    @Body() Map<String, dynamic> body,
  );

  @PUT('users/changeMyPassword')
  Future<ChangePasswordResponseModel> changeMyPassword(
    @Body() Map<String, dynamic> body,
  );
}

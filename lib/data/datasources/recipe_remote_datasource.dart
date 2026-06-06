import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/recipe_model.dart';

class RecipeRemoteDataSource {
  late final Dio _dio;

  RecipeRemoteDataSource() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout:
            const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout:
            const Duration(milliseconds: ApiConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (o) => debugPrint(o.toString()),
      ),
    );
  }

  Future<RecipesResponse> getRecipes({
    int limit = ApiConstants.defaultLimit,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.recipesEndpoint,
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return RecipesResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<RecipeModel> getRecipeById(int id) async {
    try {
      final response =
          await _dio.get('${ApiConstants.recipesEndpoint}/$id');
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timed out. Please check your internet.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 404) return Exception('Recipe not found.');
        if (statusCode == 500) return Exception('Server error. Try again later.');
        return Exception('Server returned status $statusCode.');
      case DioExceptionType.connectionError:
        return Exception('No internet connection.');
      default:
        return Exception('Something went wrong: ${e.message}');
    }
  }
}

void debugPrint(String message) {
  // ignore: avoid_print
  print('[RecipeApp] $message');
}

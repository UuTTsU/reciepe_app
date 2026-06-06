import '../datasources/recipe_remote_datasource.dart';
import '../models/recipe_model.dart';

abstract class RecipeRepository {
  Future<RecipesResponse> getRecipes({int limit, int skip});
  Future<RecipeModel> getRecipeById(int id);
}

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource _remoteDataSource;

  RecipeRepositoryImpl(this._remoteDataSource);

  @override
  Future<RecipesResponse> getRecipes({int limit = 30, int skip = 0}) async {
    return await _remoteDataSource.getRecipes(limit: limit, skip: skip);
  }

  @override
  Future<RecipeModel> getRecipeById(int id) async {
    return await _remoteDataSource.getRecipeById(id);
  }
}

import 'package:get_it/get_it.dart';
import '../data/datasources/recipe_remote_datasource.dart';
import '../data/repositories/recipe_repository.dart';
import '../presentation/blocs/recipe_detail_bloc.dart';
import '../presentation/blocs/recipes_bloc.dart';

final GetIt sl = GetIt.instance;

void setupDependencies() {
  // Data sources
  sl.registerLazySingleton<RecipeRemoteDataSource>(
    () => RecipeRemoteDataSource(),
  );

  // Repositories
  sl.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(sl<RecipeRemoteDataSource>()),
  );

  // BLoCs
  sl.registerFactory<RecipesBloc>(
    () => RecipesBloc(sl<RecipeRepository>()),
  );

  sl.registerFactory<RecipeDetailBloc>(
    () => RecipeDetailBloc(sl<RecipeRepository>()),
  );
}

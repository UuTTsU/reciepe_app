import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/recipe_model.dart';
import '../../data/repositories/recipe_repository.dart';

// Events
abstract class RecipesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadRecipes extends RecipesEvent {}

class LoadMoreRecipes extends RecipesEvent {}

class RefreshRecipes extends RecipesEvent {}

// States
abstract class RecipesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RecipesInitial extends RecipesState {}

class RecipesLoading extends RecipesState {}

class RecipesLoaded extends RecipesState {
  final List<RecipeModel> recipes;
  final bool hasMore;
  final bool isLoadingMore;

  RecipesLoaded({
    required this.recipes,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  RecipesLoaded copyWith({
    List<RecipeModel>? recipes,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return RecipesLoaded(
      recipes: recipes ?? this.recipes,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [recipes, hasMore, isLoadingMore];
}

class RecipesError extends RecipesState {
  final String message;
  RecipesError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class RecipesBloc extends Bloc<RecipesEvent, RecipesState> {
  final RecipeRepository _repository;
  static const int _pageSize = 20;
  int _skip = 0;

  RecipesBloc(this._repository) : super(RecipesInitial()) {
    on<LoadRecipes>(_onLoad);
    on<LoadMoreRecipes>(_onLoadMore);
    on<RefreshRecipes>(_onRefresh);
  }

  Future<void> _onLoad(LoadRecipes event, Emitter<RecipesState> emit) async {
    emit(RecipesLoading());
    try {
      _skip = 0;
      final response =
          await _repository.getRecipes(limit: _pageSize, skip: _skip);
      _skip = response.recipes.length;
      emit(RecipesLoaded(
        recipes: response.recipes,
        hasMore: _skip < response.total,
      ));
    } catch (e) {
      emit(RecipesError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onLoadMore(
      LoadMoreRecipes event, Emitter<RecipesState> emit) async {
    final currentState = state;
    if (currentState is RecipesLoaded && !currentState.isLoadingMore) {
      emit(currentState.copyWith(isLoadingMore: true));
      try {
        final response =
            await _repository.getRecipes(limit: _pageSize, skip: _skip);
        final allRecipes = [...currentState.recipes, ...response.recipes];
        _skip = allRecipes.length;
        emit(RecipesLoaded(
          recipes: allRecipes,
          hasMore: _skip < response.total,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> _onRefresh(
      RefreshRecipes event, Emitter<RecipesState> emit) async {
    _skip = 0;
    add(LoadRecipes());
  }
}

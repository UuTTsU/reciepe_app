import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/recipe_model.dart';
import '../../data/repositories/recipe_repository.dart';

// Events
abstract class RecipeDetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadRecipeDetail extends RecipeDetailEvent {
  final int id;
  LoadRecipeDetail(this.id);

  @override
  List<Object?> get props => [id];
}

// States
abstract class RecipeDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RecipeDetailInitial extends RecipeDetailState {}

class RecipeDetailLoading extends RecipeDetailState {}

class RecipeDetailLoaded extends RecipeDetailState {
  final RecipeModel recipe;
  RecipeDetailLoaded(this.recipe);

  @override
  List<Object?> get props => [recipe];
}

class RecipeDetailError extends RecipeDetailState {
  final String message;
  RecipeDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class RecipeDetailBloc extends Bloc<RecipeDetailEvent, RecipeDetailState> {
  final RecipeRepository _repository;

  RecipeDetailBloc(this._repository) : super(RecipeDetailInitial()) {
    on<LoadRecipeDetail>(_onLoad);
  }

  Future<void> _onLoad(
      LoadRecipeDetail event, Emitter<RecipeDetailState> emit) async {
    emit(RecipeDetailLoading());
    try {
      final recipe = await _repository.getRecipeById(event.id);
      emit(RecipeDetailLoaded(recipe));
    } catch (e) {
      emit(RecipeDetailError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}

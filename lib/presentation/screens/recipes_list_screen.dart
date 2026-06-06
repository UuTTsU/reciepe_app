import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/service_locator.dart';
import '../blocs/recipes_bloc.dart';
import '../widgets/lottie_widgets.dart' as lottie_widgets;
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class RecipesListScreen extends StatefulWidget {
  const RecipesListScreen({super.key});

  @override
  State<RecipesListScreen> createState() => _RecipesListScreenState();
}

class _RecipesListScreenState extends State<RecipesListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      final bloc = context.read<RecipesBloc>();
      final state = bloc.state;
      if (state is RecipesLoaded && state.hasMore && !state.isLoadingMore) {
        bloc.add(LoadMoreRecipes());
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RecipesBloc>()..add(LoadRecipes()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('🍽️ Recipes'),
          actions: [
            BlocBuilder<RecipesBloc, RecipesState>(
              builder: (context, state) {
                return IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () =>
                      context.read<RecipesBloc>().add(RefreshRecipes()),
                  tooltip: 'Refresh',
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<RecipesBloc, RecipesState>(
          builder: (context, state) {
            if (state is RecipesLoading) {
              return const lottie_widgets.LoadingWidget(
                  message: 'Loading recipes...');
            }
            if (state is RecipesError) {
              return lottie_widgets.ErrorWidget(
                message: state.message,
                onRetry: () =>
                    context.read<RecipesBloc>().add(LoadRecipes()),
              );
            }
            if (state is RecipesLoaded) {
              if (state.recipes.isEmpty) {
                return const lottie_widgets.EmptyWidget();
              }
              return RefreshIndicator(
                color: const Color(0xFFE65100),
                onRefresh: () async {
                  context.read<RecipesBloc>().add(RefreshRecipes());
                  await Future.delayed(const Duration(milliseconds: 600));
                },
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount:
                      state.recipes.length + (state.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= state.recipes.length) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE65100),
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }
                    final recipe = state.recipes[index];
                    return RecipeCard(
                      recipe: recipe,
                      index: index,
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            transitionDuration:
                                const Duration(milliseconds: 400),
                            pageBuilder: (_, animation, __) =>
                                FadeTransition(
                              opacity: animation,
                              child: RecipeDetailScreen(recipe: recipe),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

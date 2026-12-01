import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/validators.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_models.dart';

class ServiceSearchState extends Equatable {
  const ServiceSearchState({
    required this.selectedCategory,
    required this.query,
    required this.results,
    required this.isLoading,
  });

  final String selectedCategory;
  final String query;
  final List<Service> results;
  final bool isLoading;

  String get normalizedQuery => SearchNormalizer.normalize(query.trim());

  ServiceSearchState copyWith({
    String? selectedCategory,
    String? query,
    List<Service>? results,
    bool? isLoading,
  }) {
    return ServiceSearchState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [selectedCategory, query, results, isLoading];
}

class ServiceSearchCubit extends Cubit<ServiceSearchState> {
  ServiceSearchCubit(
    this._catalog, {
    this.skeletonDuration = const Duration(milliseconds: 420),
  }) : super(
          ServiceSearchState(
            selectedCategory: 'all',
            query: '',
            results: _catalog.getServices(),
            isLoading: false,
          ),
        );

  final CatalogRepository _catalog;
  final Duration skeletonDuration;
  Timer? _skeletonTimer;

  List<Service> _filter(String category, String query) {
    final q = SearchNormalizer.normalize(query.trim());
    return _catalog.getServices().where((s) {
      if (category != 'all' && s.category != category) return false;
      if (q.isEmpty) return true;
      final catName = _catalog.getCategoryById(s.category).name;
      final searchable = SearchNormalizer.normalize('${s.name} $catName');
      return searchable.contains(q);
    }).toList();
  }

  void selectCategory(String categoryId, {bool withSkeleton = true}) {
    _skeletonTimer?.cancel();
    final filtered = _filter(categoryId, state.query);
    if (withSkeleton && skeletonDuration > Duration.zero) {
      emit(
        state.copyWith(
          selectedCategory: categoryId,
          results: filtered,
          isLoading: true,
        ),
      );
      _skeletonTimer = Timer(skeletonDuration, () {
        if (!isClosed) {
          emit(state.copyWith(isLoading: false));
        }
      });
    } else {
      emit(
        state.copyWith(
          selectedCategory: categoryId,
          results: filtered,
          isLoading: false,
        ),
      );
    }
  }

  void updateQuery(String query) {
    _skeletonTimer?.cancel();
    final filtered = _filter(state.selectedCategory, query);
    emit(
      state.copyWith(
        query: query,
        results: filtered,
        isLoading: false,
      ),
    );
  }

  void clearQuery() => updateQuery('');

  void resetAll() {
    _skeletonTimer?.cancel();
    emit(
      ServiceSearchState(
        selectedCategory: 'all',
        query: '',
        results: _catalog.getServices(),
        isLoading: false,
      ),
    );
  }

  void triggerOpenSkeleton() {
    selectCategory(state.selectedCategory, withSkeleton: true);
  }

  @override
  Future<void> close() {
    _skeletonTimer?.cancel();
    return super.close();
  }
}

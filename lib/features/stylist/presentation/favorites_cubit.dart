import 'package:hydrated_bloc/hydrated_bloc.dart';

class FavoritesCubit extends HydratedCubit<Set<String>> {
  FavoritesCubit({Set<String>? initialFavorites})
      : super(initialFavorites ?? const {'elena', 'valeria'});

  bool isFavorite(String stylistId) => state.contains(stylistId);

  /// Toggles favorite status and returns `true` if added, `false` if removed.
  bool toggle(String stylistId) {
    final next = Set<String>.from(state);
    final added = !next.contains(stylistId);
    if (added) {
      next.add(stylistId);
    } else {
      next.remove(stylistId);
    }
    emit(next);
    return added;
  }

  void add(String stylistId) {
    if (state.contains(stylistId)) return;
    emit({...state, stylistId});
  }

  void remove(String stylistId) {
    if (!state.contains(stylistId)) return;
    final next = Set<String>.from(state)..remove(stylistId);
    emit(next);
  }

  @override
  Set<String>? fromJson(Map<String, dynamic> json) {
    final raw = json['favorites'];
    if (raw is List) {
      return raw.map((e) => e.toString()).toSet();
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(Set<String> state) {
    return {'favorites': state.toList()};
  }
}

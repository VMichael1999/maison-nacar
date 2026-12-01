import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_models.dart';

class HomeState extends Equatable {
  const HomeState({
    required this.categories,
    required this.popularServices,
    required this.team,
  });

  final List<ServiceCategory> categories;
  final List<Service> popularServices;
  final List<Stylist> team;

  @override
  List<Object?> get props => [categories, popularServices, team];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(CatalogRepository catalog)
      : super(
          HomeState(
            categories: catalog.getCategories(),
            popularServices: catalog.getPopularServices(),
            team: catalog.getStylists(),
          ),
        );
}

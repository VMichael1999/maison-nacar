import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

@immutable
class ServiceCategory extends Equatable {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.illustration,
  });

  final String id;
  final String name;
  final String illustration;

  @override
  List<Object?> get props => [id, name, illustration];
}

@immutable
class Extra extends Equatable {
  const Extra({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.price,
  });

  final String id;
  final String name;
  final int durationMin;
  final int price;

  @override
  List<Object?> get props => [id, name, durationMin, price];
}

@immutable
class Service extends Equatable {
  const Service({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMin,
    required this.basePrice,
    required this.description,
    required this.includes,
    required this.extras,
    required this.illustration,
  });

  final String id;
  final String name;
  final String category;
  final int durationMin;
  final int basePrice;
  final String description;
  final List<String> includes;
  final List<String> extras;
  final String illustration;

  String get shortDescription {
    final idx = description.indexOf('.');
    return idx >= 0 ? description.substring(0, idx + 1) : description;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        durationMin,
        basePrice,
        description,
        includes,
        extras,
        illustration,
      ];
}

@immutable
class StylistReviewSample extends Equatable {
  const StylistReviewSample({
    required this.author,
    required this.rating,
    required this.comment,
    required this.when,
  });

  final String author;
  final int rating;
  final String comment;
  final String when;

  @override
  List<Object?> get props => [author, rating, comment, when];
}

@immutable
class Stylist extends Equatable {
  const Stylist({
    required this.id,
    required this.name,
    required this.role,
    required this.categories,
    required this.priceFactor,
    required this.rating,
    required this.reviewCount,
    required this.years,
    required this.bio,
    required this.specialties,
    required this.portfolio,
    required this.avatar,
  });

  final String id;
  final String name;
  final String role;
  final List<String> categories;
  final double priceFactor;
  final double rating;
  final int reviewCount;
  final int years;
  final String bio;
  final List<String> specialties;
  final List<String> portfolio;
  final String avatar;

  String get firstName => name.split(' ').first;

  String get shortRole => role.split(' ').first;

  bool get isSenior => priceFactor > 1.0;

  int get extraPercent => ((priceFactor - 1.0) * 100).round();

  @override
  List<Object?> get props => [
        id,
        name,
        role,
        categories,
        priceFactor,
        rating,
        reviewCount,
        years,
        bio,
        specialties,
        portfolio,
        avatar,
      ];
}

sealed class StylistChoice extends Equatable {
  const StylistChoice();

  static const StylistChoice any = StylistChoiceAny();

  factory StylistChoice.specific(String id) => StylistChoiceSpecific(id);

  factory StylistChoice.fromIdOrAny(String value) =>
      value == 'any' ? any : StylistChoiceSpecific(value);

  bool get isAny => this is StylistChoiceAny;

  String? get stylistId => switch (this) {
        StylistChoiceAny() => null,
        StylistChoiceSpecific(:final id) => id,
      };

  String get key => switch (this) {
        StylistChoiceAny() => 'any',
        StylistChoiceSpecific(:final id) => id,
      };
}

final class StylistChoiceAny extends StylistChoice {
  const StylistChoiceAny();

  @override
  List<Object?> get props => const ['any'];
}

final class StylistChoiceSpecific extends StylistChoice {
  const StylistChoiceSpecific(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

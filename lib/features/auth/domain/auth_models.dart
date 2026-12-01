import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

@immutable
class NacarUser extends Equatable {
  const NacarUser({
    required this.name,
    required this.email,
    required this.phone,
  });

  static const NacarUser michaelDev = NacarUser(
    name: 'Michael Dev',
    email: 'michaeldev@gmail.com',
    phone: '987 654 321',
  );

  final String name;
  final String email;
  final String phone;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return 'M';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
      };

  factory NacarUser.fromJson(Map<String, dynamic> json) {
    return NacarUser(
      name: json['name'] as String? ?? michaelDev.name,
      email: json['email'] as String? ?? michaelDev.email,
      phone: json['phone'] as String? ?? michaelDev.phone,
    );
  }

  @override
  List<Object?> get props => [name, email, phone];
}

@immutable
class Guest extends Equatable {
  const Guest({
    required this.name,
    required this.phone,
    required this.email,
  });

  final String name;
  final String phone;
  final String email;

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'email': email,
      };

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [name, phone, email];
}

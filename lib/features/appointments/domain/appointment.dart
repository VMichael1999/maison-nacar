import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

enum AppointmentStatus {
  confirmed,
  rescheduled,
  cancelled,
  completed,
}

@immutable
class Appointment extends Equatable {
  const Appointment({
    required this.code,
    required this.serviceId,
    required this.stylistId,
    this.assigned = false,
    this.extras = const [],
    required this.date,
    required this.time,
    required this.durationMin,
    required this.price,
    this.note = '',
    this.rating,
    required this.status,
  });

  final String code;
  final String serviceId;
  final String stylistId;
  final bool assigned;
  final List<String> extras;
  final String date;
  final String time;
  final int durationMin;
  final int price;
  final String note;
  final int? rating;
  final AppointmentStatus status;

  bool get isRated => rating != null && rating! > 0;

  bool get isActive => status != AppointmentStatus.cancelled;

  Appointment copyWith({
    String? code,
    String? serviceId,
    String? stylistId,
    bool? assigned,
    List<String>? extras,
    String? date,
    String? time,
    int? durationMin,
    int? price,
    String? note,
    int? rating,
    AppointmentStatus? status,
  }) {
    return Appointment(
      code: code ?? this.code,
      serviceId: serviceId ?? this.serviceId,
      stylistId: stylistId ?? this.stylistId,
      assigned: assigned ?? this.assigned,
      extras: extras ?? this.extras,
      date: date ?? this.date,
      time: time ?? this.time,
      durationMin: durationMin ?? this.durationMin,
      price: price ?? this.price,
      note: note ?? this.note,
      rating: rating ?? this.rating,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        code,
        serviceId,
        stylistId,
        assigned,
        extras,
        date,
        time,
        durationMin,
        price,
        note,
        rating,
        status,
      ];
}

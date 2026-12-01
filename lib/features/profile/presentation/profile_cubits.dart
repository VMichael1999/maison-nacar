import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class ReminderPrefs extends Equatable {
  const ReminderPrefs({
    this.dayBefore = true,
    this.twoHoursBefore = true,
    this.promotions = false,
  });

  final bool dayBefore;
  final bool twoHoursBefore;
  final bool promotions;

  ReminderPrefs copyWith({
    bool? dayBefore,
    bool? twoHoursBefore,
    bool? promotions,
  }) {
    return ReminderPrefs(
      dayBefore: dayBefore ?? this.dayBefore,
      twoHoursBefore: twoHoursBefore ?? this.twoHoursBefore,
      promotions: promotions ?? this.promotions,
    );
  }

  @override
  List<Object?> get props => [dayBefore, twoHoursBefore, promotions];
}

class ReminderPrefsCubit extends HydratedCubit<ReminderPrefs> {
  ReminderPrefsCubit() : super(const ReminderPrefs());

  bool toggleDayBefore() {
    final next = !state.dayBefore;
    emit(state.copyWith(dayBefore: next));
    return next;
  }

  bool toggleTwoHoursBefore() {
    final next = !state.twoHoursBefore;
    emit(state.copyWith(twoHoursBefore: next));
    return next;
  }

  bool togglePromotions() {
    final next = !state.promotions;
    emit(state.copyWith(promotions: next));
    return next;
  }

  @override
  ReminderPrefs? fromJson(Map<String, dynamic> json) {
    return ReminderPrefs(
      dayBefore: json['d1'] as bool? ?? true,
      twoHoursBefore: json['h2'] as bool? ?? true,
      promotions: json['promo'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic>? toJson(ReminderPrefs state) {
    return {
      'd1': state.dayBefore,
      'h2': state.twoHoursBefore,
      'promo': state.promotions,
    };
  }
}

class SalonScheduleRow extends Equatable {
  const SalonScheduleRow({
    required this.daysLabel,
    required this.hoursLabel,
    required this.weekdays,
  });

  final String daysLabel;
  final String hoursLabel;
  final List<int> weekdays; // DateTime.monday..DateTime.sunday

  bool isToday(DateTime today) => weekdays.contains(today.weekday);

  @override
  List<Object?> get props => [daysLabel, hoursLabel, weekdays];
}

abstract final class SalonInfo {
  static const String name = 'Maison Nácar';
  static const String district = 'Barranco, Lima';
  static const String addressFull = 'Av. San Martín 512, Barranco, Lima';
  static const String addressShort = 'Av. San Martín 512, Barranco';
  static const String addressReference = 'A dos cuadras del Parque Municipal';
  static const String phoneDisplay = '01 247 5512';
  static const String email = 'hola@maisonnacar.pe';

  static const List<SalonScheduleRow> schedule = [
    SalonScheduleRow(
      daysLabel: 'Lunes a viernes',
      hoursLabel: '9:00 – 20:00',
      weekdays: [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
      ],
    ),
    SalonScheduleRow(
      daysLabel: 'Sábado',
      hoursLabel: '9:00 – 18:00',
      weekdays: [DateTime.saturday],
    ),
    SalonScheduleRow(
      daysLabel: 'Domingo',
      hoursLabel: 'Cerrado',
      weekdays: [DateTime.sunday],
    ),
  ];

  static bool isOpenOn(DateTime date) => date.weekday != DateTime.sunday;
}

class ProfileStats extends Equatable {
  const ProfileStats({
    required this.activeAppointmentsCount,
    required this.favoritesCount,
    required this.reviewsCount,
  });

  final int activeAppointmentsCount;
  final int favoritesCount;
  final int reviewsCount;

  @override
  List<Object?> get props => [
        activeAppointmentsCount,
        favoritesCount,
        reviewsCount,
      ];
}

class ProfileCubit extends Cubit<ProfileStats> {
  ProfileCubit()
      : super(
          const ProfileStats(
            activeAppointmentsCount: 3,
            favoritesCount: 2,
            reviewsCount: 1,
          ),
        );

  void sync({
    required int activeAppointmentsCount,
    required int favoritesCount,
    required int reviewsCount,
  }) {
    emit(
      ProfileStats(
        activeAppointmentsCount: activeAppointmentsCount,
        favoritesCount: favoritesCount,
        reviewsCount: reviewsCount,
      ),
    );
  }
}

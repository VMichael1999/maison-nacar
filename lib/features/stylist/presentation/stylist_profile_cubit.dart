import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../appointments/domain/appointment.dart';
import '../../availability/data/availability_repository.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';

class StylistProfileState extends Equatable {
  const StylistProfileState({
    required this.stylist,
    required this.nextFreeLabel,
    required this.completedVisitsWithUser,
    required this.sampleReviews,
  });

  final Stylist stylist;
  final String nextFreeLabel;
  final int completedVisitsWithUser;
  final List<StylistReviewSample> sampleReviews;

  @override
  List<Object?> get props => [
        stylist,
        nextFreeLabel,
        completedVisitsWithUser,
        sampleReviews,
      ];
}

class StylistProfileCubit extends Cubit<StylistProfileState> {
  StylistProfileCubit({
    required CatalogRepository catalog,
    required AvailabilityRepository availability,
    required AppointmentRepository appointments,
    String initialStylistId = 'sofia',
  })  : _catalog = catalog,
        _availability = availability,
        _appointments = appointments,
        super(
          _buildState(
            catalog: catalog,
            availability: availability,
            appointments: appointments,
            stylistId: initialStylistId,
          ),
        );

  final CatalogRepository _catalog;
  final AvailabilityRepository _availability;
  final AppointmentRepository _appointments;

  static StylistProfileState _buildState({
    required CatalogRepository catalog,
    required AvailabilityRepository availability,
    required AppointmentRepository appointments,
    required String stylistId,
  }) {
    final stylist = catalog.getStylistById(stylistId);
    final nf = availability.nextFreeForStylist(stylist.id);
    final visits = appointments
        .getAll()
        .where(
          (a) =>
              a.stylistId == stylist.id &&
              a.status == AppointmentStatus.completed,
        )
        .length;
    return StylistProfileState(
      stylist: stylist,
      nextFreeLabel: availability.formatNextFreeLabel(nf),
      completedVisitsWithUser: visits,
      sampleReviews: catalog.getSampleReviews(),
    );
  }

  void loadStylist(String stylistId) {
    emit(
      _buildState(
        catalog: _catalog,
        availability: _availability,
        appointments: _appointments,
        stylistId: stylistId,
      ),
    );
  }
}

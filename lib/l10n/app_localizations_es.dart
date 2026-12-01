// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Maison Nácar';

  @override
  String get brandWordmark => 'MAISON NÁCAR';

  @override
  String get splashTagline => 'Tu momento, reservado';

  @override
  String get weAwaitYou => 'Te esperamos';

  @override
  String get skip => 'Saltar';

  @override
  String get next => 'Siguiente';

  @override
  String get start => 'Empezar';

  @override
  String get back => 'Volver';

  @override
  String get close => 'Cerrar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get done => 'Listo';

  @override
  String get understood => 'Entendido';

  @override
  String get change => 'Cambiar';

  @override
  String get undo => 'Deshacer';

  @override
  String get retry => 'Reintentar';

  @override
  String get onb1Title => 'Reserva en cuatro toques';

  @override
  String get onb1Subtitle =>
      'Servicio, estilista, fecha y listo. Sin formularios largos ni llamadas.';

  @override
  String get onb1PillNoCalls => 'Sin llamadas';

  @override
  String get onb1PillInstant => 'Confirmación al instante';

  @override
  String get onb1SlideHint => 'Desliza para confirmar';

  @override
  String get onb2Title => 'Elige a tu estilista de confianza';

  @override
  String get onb2Subtitle =>
      'Mira su trabajo, sus reseñas y su próxima hora libre antes de reservar.';

  @override
  String get onb2PillReviews => '4.9 · 212 reseñas';

  @override
  String get onb2PillFavorite => 'Tu favorita';

  @override
  String get onb2Tomorrow10 => 'Mañana 10:00';

  @override
  String get onb3Title => 'Te recordamos tu cita';

  @override
  String get onb3Subtitle =>
      'Avisos un día y dos horas antes. Cambia o cancela gratis hasta 24 horas antes.';

  @override
  String get onb3Now => 'ahora';

  @override
  String get onb3NotifTitle => 'Tu cita es mañana';

  @override
  String onb3NotifBody(String date) {
    return 'Balayage con Sofía, $date a las 10:00. ¿Confirmas que vienes?';
  }

  @override
  String get onb3Confirm => 'Confirmo';

  @override
  String get onb3PillFree24h => 'Gratis hasta 24 h antes';

  @override
  String get loginTagline => 'Te estábamos esperando';

  @override
  String get loginTitle => 'Bienvenido de vuelta';

  @override
  String get loginSubtitle => 'Inicia sesión para ver y cambiar tus citas.';

  @override
  String get emailPlaceholder => 'Correo';

  @override
  String get passwordPlaceholder => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get forgotPasswordQuestion => '¿Olvidaste tu contraseña?';

  @override
  String get loginAction => 'Iniciar sesión';

  @override
  String get orContinueWith => 'o continúa con';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get noAccountQuestion => '¿No tienes cuenta?';

  @override
  String get registerAction => 'Regístrate';

  @override
  String get exploreAsGuest => 'Explorar sin cuenta';

  @override
  String get signupTitle => 'Crea tu cuenta';

  @override
  String get signupSubtitle =>
      'Guarda tus estilistas favoritas y gestiona tus citas.';

  @override
  String get fullNamePlaceholder => 'Nombre y apellido';

  @override
  String get phonePrefix => '+51';

  @override
  String get phonePlaceholder => 'Celular';

  @override
  String get passwordWeak => 'Débil';

  @override
  String get passwordMedium => 'Media';

  @override
  String get passwordStrong => 'Fuerte';

  @override
  String get termsText =>
      'Acepto los términos y la política de privacidad, y recibir recordatorios por WhatsApp.';

  @override
  String get createAccountAction => 'Crear cuenta';

  @override
  String get hasAccountQuestion => '¿Ya tienes cuenta?';

  @override
  String get forgotStep1Title => 'Recupera tu contraseña';

  @override
  String get forgotStep1Subtitle =>
      'Te enviamos un código de 4 dígitos a tu correo.';

  @override
  String get sendCodeAction => 'Enviar código';

  @override
  String get forgotStep2Title => 'Revisa tu correo';

  @override
  String get forgotStep2SubtitlePrefix => 'Escribe el código que enviamos a ';

  @override
  String get verifyAction => 'Verificar';

  @override
  String resendCodeIn(int seconds) {
    return 'Reenviar código en $seconds s';
  }

  @override
  String get resendCode => 'Reenviar código';

  @override
  String get forgotStep3Title => 'Nueva contraseña';

  @override
  String get forgotStep3Subtitle =>
      'Usa al menos 8 caracteres, una mayúscula y un número.';

  @override
  String get newPasswordPlaceholder => 'Nueva contraseña';

  @override
  String get repeatPasswordPlaceholder => 'Repite la contraseña';

  @override
  String get savePasswordAction => 'Guardar contraseña';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabServices => 'Servicios';

  @override
  String get tabAppointments => 'Citas';

  @override
  String get tabProfile => 'Perfil';

  @override
  String homeGreetingUser(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeGreetingGuest => 'Hola';

  @override
  String get homeSubtitleUser => '¿Qué te regalamos esta semana?';

  @override
  String get homeSubtitleGuest =>
      'Reserva sin cuenta o inicia sesión para guardar tus citas.';

  @override
  String get nextAppointmentTitle => 'Tu próxima cita';

  @override
  String withStylist(String name) {
    return 'con $name';
  }

  @override
  String withStylistAt(String name, String time) {
    return 'con $name · $time';
  }

  @override
  String get bookAnotherCta => 'Reserva otra cita';

  @override
  String get bookYourCta => 'Reserva tu cita';

  @override
  String get bookCtaSubtitle =>
      'Elige servicio, estilista y hora en un minuto.';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get mostRequestedTitle => 'Los más pedidos';

  @override
  String get seeAll => 'Ver todos';

  @override
  String get repeatLastVisitTitle => 'Repite tu última visita';

  @override
  String get repeatAction => 'Repetir';

  @override
  String get ourTeamTitle => 'Nuestro equipo';

  @override
  String get promoTitlePrefix => 'Martes de ';

  @override
  String get promoTitleAccent => 'color';

  @override
  String get promoSubtitle =>
      '15 % en balayage y mechas, todos los martes de noviembre.';

  @override
  String get promoBadge => 'Se aplica en el salón';

  @override
  String get servicesTitle => 'Servicios';

  @override
  String get searchServicesHint => 'Busca balayage, uñas, masaje…';

  @override
  String get clearSearch => 'Borrar';

  @override
  String get allCategories => 'Todos';

  @override
  String get servicesCountOne => '1 servicio';

  @override
  String servicesCountMany(int count) {
    return '$count servicios';
  }

  @override
  String fromPrice(String price) {
    return 'Desde $price';
  }

  @override
  String fromPriceLower(String price) {
    return 'desde $price';
  }

  @override
  String noResultsTitle(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String get noResultsSubtitle =>
      'Revisa cómo lo escribiste o elige una categoría.';

  @override
  String get seeAllServices => 'Ver todos los servicios';

  @override
  String get includesTitle => 'Incluye';

  @override
  String get addExtraTitle => 'Agrega un extra';

  @override
  String get addExtraOptional => 'Agrega un extra (opcional)';

  @override
  String get whoPerformsTitle => 'Quién lo realiza';

  @override
  String get finalPriceNote =>
      'El precio final depende de la estilista y del largo de tu cabello. Lo ves antes de confirmar.';

  @override
  String get fromLabel => 'Desde';

  @override
  String get fromWithOneExtra => 'Desde, con 1 extra';

  @override
  String fromWithManyExtras(int count) {
    return 'Desde, con $count extras';
  }

  @override
  String get bookAction => 'Reservar';

  @override
  String bookWithStylist(String name) {
    return 'Reservar con $name';
  }

  @override
  String reviewsCount(int count) {
    return '$count reseñas';
  }

  @override
  String get yearsExperience => 'años de experiencia';

  @override
  String get visitsWithYou => 'visitas contigo';

  @override
  String nextFreeSlot(String slot) {
    return 'Próxima hora libre: $slot';
  }

  @override
  String freeAtSlot(String slot) {
    return 'Libre $slot';
  }

  @override
  String get noFreeSlotsShort => 'Sin horas';

  @override
  String aboutStylistTitle(String name) {
    return 'Sobre $name';
  }

  @override
  String get specialtiesTitle => 'Especialidades';

  @override
  String get portfolioTitle => 'Su trabajo';

  @override
  String get reviewsTitle => 'Reseñas';

  @override
  String seeAllReviews(int count) {
    return 'Ver las $count';
  }

  @override
  String stylistReviewsSheetTitle(String name) {
    return 'Reseñas de $name';
  }

  @override
  String get favoriteTag => 'Favorita';

  @override
  String get viewProfile => 'Ver perfil';

  @override
  String get seniorLabel => 'senior';

  @override
  String get step1Name => 'Servicio';

  @override
  String get step2Name => 'Estilista';

  @override
  String get step3Name => 'Fecha y hora';

  @override
  String get step4Name => 'Confirmar';

  @override
  String get bookingFlowSubtitle => 'Reserva tu cita';

  @override
  String get rescheduleFlowSubtitle => 'Reprogramar cita';

  @override
  String get step1Title => 'Elige tu servicio';

  @override
  String get step1LeadDefault => 'Toca un servicio para ver sus extras.';

  @override
  String step1LeadLocked(String name) {
    return 'Servicios que realiza $name.';
  }

  @override
  String withStylistChip(String name) {
    return 'Con $name';
  }

  @override
  String get step2Title => 'Elige a tu estilista';

  @override
  String step2Lead(String service, String withExtras) {
    return 'Precios para $service$withExtras. La tarifa cambia según la experiencia.';
  }

  @override
  String get withExtrasSuffix => ' con extras';

  @override
  String get anyStylistTitle => 'Cualquier estilista';

  @override
  String get anyStylistSubtitle =>
      'Te asignamos a quien esté libre. Más horas disponibles.';

  @override
  String get anyStylistLower => 'cualquier estilista';

  @override
  String get step3Title => 'Elige fecha y hora';

  @override
  String step3LeadAny(String duration) {
    return 'Horas libres de todo el equipo. Duración: $duration.';
  }

  @override
  String step3LeadStylist(String name, String duration) {
    return 'Horas libres de $name. Duración: $duration.';
  }

  @override
  String get currentAppointmentBanner => 'Tu cita actual: ';

  @override
  String get seeCalendar => 'Ver calendario';

  @override
  String get todayLabel => 'Hoy';

  @override
  String get tomorrowLabel => 'Mañana';

  @override
  String get morningTitle => 'Mañana';

  @override
  String get afternoonTitle => 'Tarde';

  @override
  String get eveningTitle => 'Noche';

  @override
  String get slotsCountOne => '1 hora';

  @override
  String slotsCountMany(int count) {
    return '$count horas';
  }

  @override
  String get legendMostRequested => 'Más pedida';

  @override
  String get legendLastSpot => 'Último cupo';

  @override
  String get legendFreeSlots => 'Horas libres';

  @override
  String get legendFewSlots => 'Pocas horas';

  @override
  String get legendClosedOrFull => 'Cerrado o lleno';

  @override
  String noSlotsTitle(String date) {
    return 'No quedan horas el $date';
  }

  @override
  String get noSlotsTeamSubtitle =>
      'Todo el equipo está ocupado ese día. Prueba otra fecha o únete a la lista de espera.';

  @override
  String noSlotsStylistSubtitle(String name) {
    return '$name tiene la agenda llena ese día. Prueba otra fecha o únete a la lista de espera.';
  }

  @override
  String altDayChip(String date, int count) {
    return '$date · $count horas';
  }

  @override
  String get seeSlotsAnyStylist => 'Ver horas con cualquier estilista';

  @override
  String get notifyMeWaitlist => 'Avísame si se libera';

  @override
  String get calendarSheetTitle => 'Elige una fecha';

  @override
  String get calendarSheetSubtitle =>
      'Los días sin punto no tienen horas libres.';

  @override
  String get waitlistTitle => 'Lista de espera';

  @override
  String waitlistSubtitleAny(String date) {
    return 'Te escribimos por WhatsApp si se libera una hora el $date.';
  }

  @override
  String waitlistSubtitleStylist(String date, String name) {
    return 'Te escribimos por WhatsApp si se libera una hora el $date con $name.';
  }

  @override
  String get waitlistQuestion => '¿En qué momento te viene mejor?';

  @override
  String get waitlistAnyTime => 'Cualquier hora';

  @override
  String get joinWaitlistAction => 'Unirme a la lista';

  @override
  String get notNow => 'Ahora no';

  @override
  String get almostThereBanner => '¡Ya casi! Revisa tu reserva';

  @override
  String get stylistLabel => 'Estilista';

  @override
  String get assignedBadge => 'asignada';

  @override
  String get dateLabel => 'Fecha';

  @override
  String get timeLabel => 'Hora';

  @override
  String get durationLabel => 'Duración';

  @override
  String get totalToPayAtSalon => 'Total a pagar en el salón';

  @override
  String noteForStylistTitle(String name) {
    return 'Nota para $name';
  }

  @override
  String get optionalTag => '(opcional)';

  @override
  String get notePlaceholder =>
      'Referencias, sensibilidad del cuero cabelludo o lo que quieras que sepa.';

  @override
  String get guaranteeCardTitle => 'Tarjeta de garantía';

  @override
  String get guaranteeCardSubEmpty =>
      'Agrega una tarjeta. No cobramos nada ahora.';

  @override
  String guaranteeCardSubSelected(String brand, String last4) {
    return '$brand •••• $last4 · Cambiar';
  }

  @override
  String get guaranteeLockNote =>
      'No cobramos nada ahora. Pagas en el salón, después de tu cita. Cambia o cancela gratis hasta 24 horas antes. ';

  @override
  String get viewPolicyLink => 'Ver política';

  @override
  String get noChargesNowTrust => 'Sin cobros ahora · Confirmación al instante';

  @override
  String get reviewChangeAction => 'Revisar cambio';

  @override
  String slideToConfirmBooking(String price) {
    return 'Desliza para confirmar · $price';
  }

  @override
  String get confirmingBooking => 'Confirmando tu cita…';

  @override
  String get bookingConfirmedFlash => '¡Reserva confirmada!';

  @override
  String get slideToConfirmReschedule => 'Desliza para confirmar el cambio';

  @override
  String get savingChange => 'Guardando el cambio…';

  @override
  String get appointmentRescheduledFlash => '¡Cita reprogramada!';

  @override
  String get slideToConfirmCancel => 'Desliza para cancelar la cita';

  @override
  String get cancellingAppointment => 'Cancelando…';

  @override
  String get appointmentCancelledFlash => 'Cita cancelada';

  @override
  String slideSemanticsHint(String label) {
    return '$label. Desliza hacia la derecha o presiona Enter.';
  }

  @override
  String get howToContinueTitle => '¿Cómo quieres continuar?';

  @override
  String get howToContinueSubtitle =>
      'Para confirmar necesitamos saber quién viene.';

  @override
  String get continueAsGuest => 'Continuar como invitado';

  @override
  String get accountBenefitNote =>
      'Con una cuenta ves, cambias y repites tus citas desde la app.';

  @override
  String get yourDataTitle => 'Tus datos';

  @override
  String get yourDataSubtitle =>
      'Te enviamos la confirmación y los recordatorios aquí.';

  @override
  String get saveAndContinue => 'Guardar y continuar';

  @override
  String get addCardTitle => 'Agregar tarjeta';

  @override
  String get addCardSubtitle => 'Solo como garantía. No cobramos nada ahora.';

  @override
  String get cardNumberPlaceholder => 'Número de tarjeta';

  @override
  String get cardExpiryPlaceholder => 'MM/AA';

  @override
  String get cardCvvPlaceholder => 'CVV';

  @override
  String get cardHolderPlaceholder => 'Nombre en la tarjeta';

  @override
  String get saveCardAction => 'Guardar tarjeta';

  @override
  String get cardEncryptedNote => 'Cifrada. No guardamos el CVV.';

  @override
  String get cardNumberError => 'Revisa el número de la tarjeta.';

  @override
  String get cardExpiryError => 'La fecha debe ser MM/AA y no estar vencida.';

  @override
  String get cardCvvError => 'El CVV tiene 3 o 4 dígitos.';

  @override
  String get pickCardSubtitle =>
      'No se cobra nada ahora. Solo se usa si no asistes o cancelas tarde.';

  @override
  String get selectedBadge => 'Elegida';

  @override
  String get addAnotherCard => 'Agregar otra tarjeta';

  @override
  String expiresLabel(String expiry) {
    return 'Vence $expiry';
  }

  @override
  String get slotTakenTitle => 'Esa hora se acaba de ocupar';

  @override
  String slotTakenWithAlts(String time, String date) {
    return 'Alguien reservó las $time del $date hace un momento. Estas son las horas más cercanas:';
  }

  @override
  String slotTakenNoAlts(String time, String date) {
    return 'Alguien reservó las $time del $date y no quedan más horas ese día.';
  }

  @override
  String get chooseAnotherDayOrTime => 'Elegir otro día u hora';

  @override
  String get chooseAnotherDay => 'Elegir otro día';

  @override
  String get bookingDoneTitle => 'Todo listo';

  @override
  String get bookingDoneSubtitle =>
      'Tu cita está confirmada.\nTe enviamos el detalle por WhatsApp y correo.';

  @override
  String get placeLabel => 'Lugar';

  @override
  String get salonLocationShort => 'Barranco, Lima';

  @override
  String get payAtSalonLabel => 'Pagas en el salón';

  @override
  String get addToCalendarAction => 'Añadir al calendario';

  @override
  String get viewOrRescheduleAction => 'Ver o reprogramar';

  @override
  String get backToHomeAction => 'Volver al inicio';

  @override
  String get countdownPrefix => 'Te llevamos al inicio en ';

  @override
  String get secondSingular => 'segundo';

  @override
  String get secondsPlural => 'segundos';

  @override
  String get stayHereAction => 'Quedarme';

  @override
  String get myAppointmentsTitle => 'Mis citas';

  @override
  String get upcomingTab => 'Próximas';

  @override
  String get pastTab => 'Pasadas';

  @override
  String get statusConfirmed => 'Confirmada';

  @override
  String get statusRescheduled => 'Reprogramada';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get statusCompleted => 'Completada';

  @override
  String get rateAction => 'Calificar';

  @override
  String get bookAgainAction => 'Reservar de nuevo';

  @override
  String get noUpcomingTitle => 'No tienes citas próximas';

  @override
  String get noUpcomingSubLogged =>
      'Reserva tu próximo momento en Maison Nácar.';

  @override
  String get noUpcomingSubGuest =>
      'Reserva como invitado o inicia sesión para ver tus citas.';

  @override
  String get bookAppointmentAction => 'Reservar cita';

  @override
  String get noPastTitle => 'Aún no hay visitas pasadas';

  @override
  String get noPastSubtitle =>
      'Aquí verás tus citas anteriores para calificarlas o repetirlas.';

  @override
  String get yourAppointmentTitle => 'Tu cita';

  @override
  String get extrasLabel => 'Extras';

  @override
  String get codeLabel => 'Código';

  @override
  String yourNoteLabel(String note) {
    return 'Tu nota: «$note»';
  }

  @override
  String get salonAddressFull => 'Av. San Martín 512, Barranco, Lima';

  @override
  String get salonAddressShort => 'Av. San Martín 512, Barranco';

  @override
  String get salonAddressRef => 'A dos cuadras del Parque Municipal';

  @override
  String get directionsAction => 'Cómo llegar';

  @override
  String get calendarAction => 'Calendario';

  @override
  String get whatsappAction => 'WhatsApp';

  @override
  String get callAction => 'Llamar';

  @override
  String get emailAction => 'Correo';

  @override
  String get rescheduleAction => 'Reprogramar';

  @override
  String get cancelAppointmentAction => 'Cancelar cita';

  @override
  String get cancelPolicyLateNote =>
      'Faltan menos de 24 horas: cambiar o cancelar ahora tiene un costo de S/ 50.';

  @override
  String cancelPolicyFreeUntil(String date, String time) {
    return 'Cambia o cancela gratis hasta el $date a las $time.';
  }

  @override
  String get yourRatingLabel => 'Tu calificación';

  @override
  String get rateVisitAction => 'Calificar visita';

  @override
  String get repeatThisAppointmentAction => 'Repetir esta cita';

  @override
  String get rescheduleSheetTitle => '¿Cambiamos tu cita?';

  @override
  String get beforeLabel => 'Antes';

  @override
  String get nowLabel => 'Ahora';

  @override
  String get rescheduleLateWarning =>
      'Faltan menos de 24 horas para tu cita. Este cambio tiene un costo de S/ 50 que se paga en el salón.';

  @override
  String get rescheduleFreeOk =>
      'Sin costo: faltan más de 24 horas para tu cita.';

  @override
  String get chooseAnotherTime => 'Elegir otra hora';

  @override
  String get cancelSheetTitle => '¿Cancelar tu cita?';

  @override
  String get cancelLateWarning =>
      'Faltan menos de 24 horas. Si cancelas, cobraremos S/ 50 a tu tarjeta de garantía. ¿Prefieres reprogramar?';

  @override
  String get cancelFreeOk => 'Cancelación sin costo: faltan más de 24 horas.';

  @override
  String get cancelReasonQuestion => '¿Nos cuentas por qué? (opcional)';

  @override
  String get cancelReason1 => 'No puedo asistir';

  @override
  String get cancelReason2 => 'Encontré otra hora';

  @override
  String get cancelReason3 => 'Me siento mal';

  @override
  String get cancelReason4 => 'Otro motivo';

  @override
  String get betterRescheduleAction => 'Mejor reprogramar';

  @override
  String get keepMyAppointmentAction => 'Mantener mi cita';

  @override
  String get rateScreenTitle => 'Califica tu visita';

  @override
  String howWasItWith(String name) {
    return '¿Cómo te fue con $name?';
  }

  @override
  String get ratingLabel1 => 'No fue lo que esperaba';

  @override
  String get ratingLabel2 => 'Puede mejorar';

  @override
  String get ratingLabel3 => 'Estuvo bien';

  @override
  String get ratingLabel4 => 'Muy buena';

  @override
  String get ratingLabel5 => '¡Me encantó!';

  @override
  String get whatWouldYouHighlight => '¿Qué destacarías?';

  @override
  String get reviewTagResult => 'Resultado';

  @override
  String get reviewTagPunctuality => 'Puntualidad';

  @override
  String get reviewTagCare => 'Trato';

  @override
  String get reviewTagCleanliness => 'Limpieza';

  @override
  String get reviewTagAmbience => 'Ambiente';

  @override
  String get reviewTagAdvice => 'Asesoría';

  @override
  String get tellUsMoreOptional => 'Cuéntanos más (opcional)';

  @override
  String get submitRatingAction => 'Enviar calificación';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get guestLabel => 'Invitada';

  @override
  String get guestProfileSubtitle =>
      'Inicia sesión para guardar tus citas y favoritas.';

  @override
  String get statAppointments => 'citas';

  @override
  String get statFavorites => 'favoritas';

  @override
  String get statReviews => 'reseñas';

  @override
  String get myDataRow => 'Mis datos';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get phoneChangeVerificationNote =>
      'Para cambiar tu celular te enviaremos un código de verificación.';

  @override
  String get favoriteStylistsRow => 'Estilistas favoritas';

  @override
  String get guaranteeCardsRow => 'Tarjetas de garantía';

  @override
  String get noneLabel => 'Ninguna';

  @override
  String get reminder1DayTitle => 'Recordatorio un día antes';

  @override
  String get reminder1DaySubtitle => 'Por WhatsApp y notificación';

  @override
  String get reminder2HoursTitle => 'Recordatorio dos horas antes';

  @override
  String get reminder2HoursSubtitle => 'Para que llegues a tiempo';

  @override
  String get promotionsPrefTitle => 'Promociones';

  @override
  String get promotionsPrefSubtitle => 'Una o dos al mes, como mucho';

  @override
  String get theSalonRow => 'El salón';

  @override
  String get theSalonSubtitle => 'Dirección, horario y reglas';

  @override
  String get cancellationPolicyRow => 'Política de cancelación';

  @override
  String get whatsappHelpRow => 'Ayuda por WhatsApp';

  @override
  String get logoutRow => 'Cerrar sesión';

  @override
  String get versionFooter => 'Maison Nácar · versión 1.0';

  @override
  String get cardsScreenTitle => 'Tarjetas';

  @override
  String get defaultCardBadge => 'Predeterminada';

  @override
  String get useThisCardBadge => 'Usar esta';

  @override
  String get noCardsTitle => 'Sin tarjetas';

  @override
  String get noCardsSubtitle =>
      'Agrega una para reservar. No cobramos nada ahora.';

  @override
  String get cardsGuaranteeExplanation =>
      'Tu tarjeta solo queda como garantía de la reserva. Pagas en el salón, después de tu cita. Solo cobramos S/ 50 si no asistes o cancelas con menos de 24 horas.';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get markAllAsRead => 'Marcar todo como leído';

  @override
  String get allCaughtUpTitle => 'Todo al día';

  @override
  String get allCaughtUpSubtitle => 'Aquí verás tus recordatorios y novedades.';

  @override
  String get scheduleTitle => 'Horario';

  @override
  String get openTodayBadge => 'Abierto hoy';

  @override
  String get closedTodayBadge => 'Cerrado hoy';

  @override
  String get scheduleMonFri => 'Lunes a viernes';

  @override
  String get scheduleMonFriHours => '9:00 – 20:00';

  @override
  String get scheduleSat => 'Sábado';

  @override
  String get scheduleSatHours => '9:00 – 18:00';

  @override
  String get scheduleSun => 'Domingo';

  @override
  String get scheduleSunClosed => 'Cerrado';

  @override
  String get contactTitle => 'Contacto';

  @override
  String get beforeYourVisitTitle => 'Antes de tu visita';

  @override
  String get salonRule1 =>
      'Llega 10 minutos antes para tu bebida de bienvenida.';

  @override
  String get salonRule2 =>
      'Tolerancia de 15 minutos; después la cita puede acortarse.';

  @override
  String get salonRule3 => 'Cambia o cancela gratis hasta 24 horas antes.';

  @override
  String get salonRule4 => 'Pagas al final con tarjeta, Yape o efectivo.';

  @override
  String get favoritesScreenTitle => 'Tus favoritas';

  @override
  String get noFavoritesTitle => 'Aún no tienes favoritas';

  @override
  String get noFavoritesSubtitle =>
      'Toca el corazón en el perfil de una estilista para guardarla aquí.';

  @override
  String get meetTheTeamAction => 'Conocer al equipo';

  @override
  String get offlineTitle => 'Sin conexión';

  @override
  String get offlineSubtitle =>
      'Revisa tu internet. Tus citas guardadas siguen disponibles cuando vuelvas.';

  @override
  String get policySheetTitle => 'Política de cancelación';

  @override
  String get policySheetSubtitle =>
      'Para cuidar el tiempo de nuestras estilistas.';

  @override
  String get policyRule1Bold => 'Gratis hasta 24 horas antes.';

  @override
  String get policyRule1Text => ' Cambia o cancela desde Mis citas sin costo.';

  @override
  String get policyRule2Bold => 'Menos de 24 horas o inasistencia:';

  @override
  String get policyRule2Text => ' cobramos S/ 50 a tu tarjeta de garantía.';

  @override
  String get policyRule3Bold => 'Tolerancia de 15 minutos.';

  @override
  String get policyRule3Text =>
      ' Después, la cita puede acortarse o reprogramarse.';

  @override
  String get policyRule4Bold => 'El pago es en el salón,';

  @override
  String get policyRule4Text =>
      ' con tarjeta, Yape o efectivo, después de tu servicio.';

  @override
  String get toastLoginCheckCredentials => 'Revisa tu correo y tu contraseña.';

  @override
  String get toastLoggedIn => 'Sesión iniciada.';

  @override
  String get toastLoggedInConfirmBooking =>
      'Sesión iniciada. Confirma tu reserva.';

  @override
  String toastLoggedInWithProvider(String provider) {
    return 'Entraste con $provider.';
  }

  @override
  String get toastPhoneValidation =>
      'El celular debe tener 9 dígitos y empezar con 9.';

  @override
  String get toastCompleteMarkedFields => 'Completa los campos marcados.';

  @override
  String get toastAcceptTerms => 'Acepta los términos para crear tu cuenta.';

  @override
  String toastAccountCreated(String name) {
    return 'Cuenta creada. ¡Bienvenido, $name!';
  }

  @override
  String get toastNewCodeSent => 'Te enviamos un código nuevo.';

  @override
  String get toastValidEmail => 'Escribe un correo válido.';

  @override
  String get toastPasswordRequirements =>
      'La contraseña necesita 8 caracteres, una mayúscula y un número.';

  @override
  String get toastPasswordsMismatch => 'Las contraseñas no coinciden.';

  @override
  String get toastPasswordUpdated =>
      'Contraseña actualizada. Ya puedes iniciar sesión.';

  @override
  String toastFavoriteAdded(String name) {
    return '$name está en tus favoritas.';
  }

  @override
  String toastFavoriteRemoved(String name) {
    return 'Quitaste a $name de tus favoritas.';
  }

  @override
  String get toastNowSeeingAllTeamSlots =>
      'Ahora ves las horas de todo el equipo.';

  @override
  String get toastSlideToRightHint =>
      'Desliza el botón hacia la derecha para confirmar.';

  @override
  String get toastAddGuaranteeCardToConfirm =>
      'Agrega una tarjeta de garantía para confirmar.';

  @override
  String toastTimeChangedReviewConfirm(String time) {
    return 'Cambiamos tu hora a las $time. Revisa y confirma.';
  }

  @override
  String get toastWaitlistJoined =>
      'Listo. Te avisaremos si se libera una hora.';

  @override
  String get toastLoginToConfirm => 'Inicia sesión para confirmar tu reserva.';

  @override
  String get toastCardSaved => 'Tarjeta guardada como garantía.';

  @override
  String get toastCardUpdated => 'Tarjeta actualizada.';

  @override
  String get toastDefaultCardUpdated => 'Tarjeta predeterminada actualizada.';

  @override
  String get toastNewAppointmentOnHome =>
      'Tu nueva cita ya aparece en tu inicio.';

  @override
  String get toastStayingOnDone =>
      'Te quedas aquí. Vuelve al inicio cuando quieras.';

  @override
  String get toastAddedToCalendar =>
      'Añadido a tu calendario, con aviso un día antes.';

  @override
  String get toastOpeningMaps => 'Abriendo Google Maps con la ruta al salón.';

  @override
  String get toastOpeningWhatsapp => 'Abriendo WhatsApp con Maison Nácar.';

  @override
  String get toastCallingSalon => 'Llamando al 01 247 5512.';

  @override
  String get toastOpeningEmail => 'Abriendo tu correo: hola@maisonnacar.pe';

  @override
  String toastAppointmentRescheduled(String date, String time) {
    return 'Listo. Tu cita ahora es el $date a las $time.';
  }

  @override
  String get toastAppointmentCancelled =>
      'Cita cancelada. Te enviamos la confirmación.';

  @override
  String get toastBookAnotherAction => 'Reservar otra';

  @override
  String toastReviewSubmitted(String name) {
    return 'Gracias. Le haremos llegar tu comentario a $name.';
  }

  @override
  String get toastEnabled => 'Activado.';

  @override
  String get toastDisabled => 'Desactivado.';

  @override
  String get toastLoggedOut => 'Cerraste sesión.';

  @override
  String get toastMarkedAllRead => 'Marcaste todo como leído.';

  @override
  String get toastStillOffline =>
      'Todavía sin conexión. Inténtalo en un momento.';

  @override
  String get dayMonShort => 'Lun';

  @override
  String get dayTueShort => 'Mar';

  @override
  String get dayWedShort => 'Mié';

  @override
  String get dayThuShort => 'Jue';

  @override
  String get dayFriShort => 'Vie';

  @override
  String get daySatShort => 'Sáb';

  @override
  String get daySunShort => 'Dom';
}

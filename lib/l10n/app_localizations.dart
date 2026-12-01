import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Maison Nácar'**
  String get appName;

  /// No description provided for @brandWordmark.
  ///
  /// In es, this message translates to:
  /// **'MAISON NÁCAR'**
  String get brandWordmark;

  /// No description provided for @splashTagline.
  ///
  /// In es, this message translates to:
  /// **'Tu momento, reservado'**
  String get splashTagline;

  /// No description provided for @weAwaitYou.
  ///
  /// In es, this message translates to:
  /// **'Te esperamos'**
  String get weAwaitYou;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @start.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get start;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @continueLabel.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @understood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get understood;

  /// No description provided for @change.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get change;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @onb1Title.
  ///
  /// In es, this message translates to:
  /// **'Reserva en cuatro toques'**
  String get onb1Title;

  /// No description provided for @onb1Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Servicio, estilista, fecha y listo. Sin formularios largos ni llamadas.'**
  String get onb1Subtitle;

  /// No description provided for @onb1PillNoCalls.
  ///
  /// In es, this message translates to:
  /// **'Sin llamadas'**
  String get onb1PillNoCalls;

  /// No description provided for @onb1PillInstant.
  ///
  /// In es, this message translates to:
  /// **'Confirmación al instante'**
  String get onb1PillInstant;

  /// No description provided for @onb1SlideHint.
  ///
  /// In es, this message translates to:
  /// **'Desliza para confirmar'**
  String get onb1SlideHint;

  /// No description provided for @onb2Title.
  ///
  /// In es, this message translates to:
  /// **'Elige a tu estilista de confianza'**
  String get onb2Title;

  /// No description provided for @onb2Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Mira su trabajo, sus reseñas y su próxima hora libre antes de reservar.'**
  String get onb2Subtitle;

  /// No description provided for @onb2PillReviews.
  ///
  /// In es, this message translates to:
  /// **'4.9 · 212 reseñas'**
  String get onb2PillReviews;

  /// No description provided for @onb2PillFavorite.
  ///
  /// In es, this message translates to:
  /// **'Tu favorita'**
  String get onb2PillFavorite;

  /// No description provided for @onb2Tomorrow10.
  ///
  /// In es, this message translates to:
  /// **'Mañana 10:00'**
  String get onb2Tomorrow10;

  /// No description provided for @onb3Title.
  ///
  /// In es, this message translates to:
  /// **'Te recordamos tu cita'**
  String get onb3Title;

  /// No description provided for @onb3Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos un día y dos horas antes. Cambia o cancela gratis hasta 24 horas antes.'**
  String get onb3Subtitle;

  /// No description provided for @onb3Now.
  ///
  /// In es, this message translates to:
  /// **'ahora'**
  String get onb3Now;

  /// No description provided for @onb3NotifTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cita es mañana'**
  String get onb3NotifTitle;

  /// No description provided for @onb3NotifBody.
  ///
  /// In es, this message translates to:
  /// **'Balayage con Sofía, {date} a las 10:00. ¿Confirmas que vienes?'**
  String onb3NotifBody(String date);

  /// No description provided for @onb3Confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmo'**
  String get onb3Confirm;

  /// No description provided for @onb3PillFree24h.
  ///
  /// In es, this message translates to:
  /// **'Gratis hasta 24 h antes'**
  String get onb3PillFree24h;

  /// No description provided for @loginTagline.
  ///
  /// In es, this message translates to:
  /// **'Te estábamos esperando'**
  String get loginTagline;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido de vuelta'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver y cambiar tus citas.'**
  String get loginSubtitle;

  /// No description provided for @emailPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get emailPlaceholder;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordPlaceholder;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPasswordQuestion;

  /// No description provided for @loginAction.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginAction;

  /// No description provided for @orContinueWith.
  ///
  /// In es, this message translates to:
  /// **'o continúa con'**
  String get orContinueWith;

  /// No description provided for @google.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get google;

  /// No description provided for @apple.
  ///
  /// In es, this message translates to:
  /// **'Apple'**
  String get apple;

  /// No description provided for @noAccountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta?'**
  String get noAccountQuestion;

  /// No description provided for @registerAction.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get registerAction;

  /// No description provided for @exploreAsGuest.
  ///
  /// In es, this message translates to:
  /// **'Explorar sin cuenta'**
  String get exploreAsGuest;

  /// No description provided for @signupTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda tus estilistas favoritas y gestiona tus citas.'**
  String get signupSubtitle;

  /// No description provided for @fullNamePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellido'**
  String get fullNamePlaceholder;

  /// No description provided for @phonePrefix.
  ///
  /// In es, this message translates to:
  /// **'+51'**
  String get phonePrefix;

  /// No description provided for @phonePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Celular'**
  String get phonePlaceholder;

  /// No description provided for @passwordWeak.
  ///
  /// In es, this message translates to:
  /// **'Débil'**
  String get passwordWeak;

  /// No description provided for @passwordMedium.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get passwordMedium;

  /// No description provided for @passwordStrong.
  ///
  /// In es, this message translates to:
  /// **'Fuerte'**
  String get passwordStrong;

  /// No description provided for @termsText.
  ///
  /// In es, this message translates to:
  /// **'Acepto los términos y la política de privacidad, y recibir recordatorios por WhatsApp.'**
  String get termsText;

  /// No description provided for @createAccountAction.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccountAction;

  /// No description provided for @hasAccountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get hasAccountQuestion;

  /// No description provided for @forgotStep1Title.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu contraseña'**
  String get forgotStep1Title;

  /// No description provided for @forgotStep1Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un código de 4 dígitos a tu correo.'**
  String get forgotStep1Subtitle;

  /// No description provided for @sendCodeAction.
  ///
  /// In es, this message translates to:
  /// **'Enviar código'**
  String get sendCodeAction;

  /// No description provided for @forgotStep2Title.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo'**
  String get forgotStep2Title;

  /// No description provided for @forgotStep2SubtitlePrefix.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código que enviamos a '**
  String get forgotStep2SubtitlePrefix;

  /// No description provided for @verifyAction.
  ///
  /// In es, this message translates to:
  /// **'Verificar'**
  String get verifyAction;

  /// No description provided for @resendCodeIn.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código en {seconds} s'**
  String resendCodeIn(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get resendCode;

  /// No description provided for @forgotStep3Title.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get forgotStep3Title;

  /// No description provided for @forgotStep3Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres, una mayúscula y un número.'**
  String get forgotStep3Subtitle;

  /// No description provided for @newPasswordPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get newPasswordPlaceholder;

  /// No description provided for @repeatPasswordPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Repite la contraseña'**
  String get repeatPasswordPlaceholder;

  /// No description provided for @savePasswordAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar contraseña'**
  String get savePasswordAction;

  /// No description provided for @tabHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get tabHome;

  /// No description provided for @tabServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get tabServices;

  /// No description provided for @tabAppointments.
  ///
  /// In es, this message translates to:
  /// **'Citas'**
  String get tabAppointments;

  /// No description provided for @tabProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get tabProfile;

  /// No description provided for @homeGreetingUser.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreetingUser(String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In es, this message translates to:
  /// **'Hola'**
  String get homeGreetingGuest;

  /// No description provided for @homeSubtitleUser.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te regalamos esta semana?'**
  String get homeSubtitleUser;

  /// No description provided for @homeSubtitleGuest.
  ///
  /// In es, this message translates to:
  /// **'Reserva sin cuenta o inicia sesión para guardar tus citas.'**
  String get homeSubtitleGuest;

  /// No description provided for @nextAppointmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu próxima cita'**
  String get nextAppointmentTitle;

  /// No description provided for @withStylist.
  ///
  /// In es, this message translates to:
  /// **'con {name}'**
  String withStylist(String name);

  /// No description provided for @withStylistAt.
  ///
  /// In es, this message translates to:
  /// **'con {name} · {time}'**
  String withStylistAt(String name, String time);

  /// No description provided for @bookAnotherCta.
  ///
  /// In es, this message translates to:
  /// **'Reserva otra cita'**
  String get bookAnotherCta;

  /// No description provided for @bookYourCta.
  ///
  /// In es, this message translates to:
  /// **'Reserva tu cita'**
  String get bookYourCta;

  /// No description provided for @bookCtaSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige servicio, estilista y hora en un minuto.'**
  String get bookCtaSubtitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categoriesTitle;

  /// No description provided for @mostRequestedTitle.
  ///
  /// In es, this message translates to:
  /// **'Los más pedidos'**
  String get mostRequestedTitle;

  /// No description provided for @seeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get seeAll;

  /// No description provided for @repeatLastVisitTitle.
  ///
  /// In es, this message translates to:
  /// **'Repite tu última visita'**
  String get repeatLastVisitTitle;

  /// No description provided for @repeatAction.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get repeatAction;

  /// No description provided for @ourTeamTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuestro equipo'**
  String get ourTeamTitle;

  /// No description provided for @promoTitlePrefix.
  ///
  /// In es, this message translates to:
  /// **'Martes de '**
  String get promoTitlePrefix;

  /// No description provided for @promoTitleAccent.
  ///
  /// In es, this message translates to:
  /// **'color'**
  String get promoTitleAccent;

  /// No description provided for @promoSubtitle.
  ///
  /// In es, this message translates to:
  /// **'15 % en balayage y mechas, todos los martes de noviembre.'**
  String get promoSubtitle;

  /// No description provided for @promoBadge.
  ///
  /// In es, this message translates to:
  /// **'Se aplica en el salón'**
  String get promoBadge;

  /// No description provided for @servicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get servicesTitle;

  /// No description provided for @searchServicesHint.
  ///
  /// In es, this message translates to:
  /// **'Busca balayage, uñas, masaje…'**
  String get searchServicesHint;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get clearSearch;

  /// No description provided for @allCategories.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allCategories;

  /// No description provided for @servicesCountOne.
  ///
  /// In es, this message translates to:
  /// **'1 servicio'**
  String get servicesCountOne;

  /// No description provided for @servicesCountMany.
  ///
  /// In es, this message translates to:
  /// **'{count} servicios'**
  String servicesCountMany(int count);

  /// No description provided for @fromPrice.
  ///
  /// In es, this message translates to:
  /// **'Desde {price}'**
  String fromPrice(String price);

  /// No description provided for @fromPriceLower.
  ///
  /// In es, this message translates to:
  /// **'desde {price}'**
  String fromPriceLower(String price);

  /// No description provided for @noResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados para «{query}»'**
  String noResultsTitle(String query);

  /// No description provided for @noResultsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa cómo lo escribiste o elige una categoría.'**
  String get noResultsSubtitle;

  /// No description provided for @seeAllServices.
  ///
  /// In es, this message translates to:
  /// **'Ver todos los servicios'**
  String get seeAllServices;

  /// No description provided for @includesTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluye'**
  String get includesTitle;

  /// No description provided for @addExtraTitle.
  ///
  /// In es, this message translates to:
  /// **'Agrega un extra'**
  String get addExtraTitle;

  /// No description provided for @addExtraOptional.
  ///
  /// In es, this message translates to:
  /// **'Agrega un extra (opcional)'**
  String get addExtraOptional;

  /// No description provided for @whoPerformsTitle.
  ///
  /// In es, this message translates to:
  /// **'Quién lo realiza'**
  String get whoPerformsTitle;

  /// No description provided for @finalPriceNote.
  ///
  /// In es, this message translates to:
  /// **'El precio final depende de la estilista y del largo de tu cabello. Lo ves antes de confirmar.'**
  String get finalPriceNote;

  /// No description provided for @fromLabel.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get fromLabel;

  /// No description provided for @fromWithOneExtra.
  ///
  /// In es, this message translates to:
  /// **'Desde, con 1 extra'**
  String get fromWithOneExtra;

  /// No description provided for @fromWithManyExtras.
  ///
  /// In es, this message translates to:
  /// **'Desde, con {count} extras'**
  String fromWithManyExtras(int count);

  /// No description provided for @bookAction.
  ///
  /// In es, this message translates to:
  /// **'Reservar'**
  String get bookAction;

  /// No description provided for @bookWithStylist.
  ///
  /// In es, this message translates to:
  /// **'Reservar con {name}'**
  String bookWithStylist(String name);

  /// No description provided for @reviewsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} reseñas'**
  String reviewsCount(int count);

  /// No description provided for @yearsExperience.
  ///
  /// In es, this message translates to:
  /// **'años de experiencia'**
  String get yearsExperience;

  /// No description provided for @visitsWithYou.
  ///
  /// In es, this message translates to:
  /// **'visitas contigo'**
  String get visitsWithYou;

  /// No description provided for @nextFreeSlot.
  ///
  /// In es, this message translates to:
  /// **'Próxima hora libre: {slot}'**
  String nextFreeSlot(String slot);

  /// No description provided for @freeAtSlot.
  ///
  /// In es, this message translates to:
  /// **'Libre {slot}'**
  String freeAtSlot(String slot);

  /// No description provided for @noFreeSlotsShort.
  ///
  /// In es, this message translates to:
  /// **'Sin horas'**
  String get noFreeSlotsShort;

  /// No description provided for @aboutStylistTitle.
  ///
  /// In es, this message translates to:
  /// **'Sobre {name}'**
  String aboutStylistTitle(String name);

  /// No description provided for @specialtiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Especialidades'**
  String get specialtiesTitle;

  /// No description provided for @portfolioTitle.
  ///
  /// In es, this message translates to:
  /// **'Su trabajo'**
  String get portfolioTitle;

  /// No description provided for @reviewsTitle.
  ///
  /// In es, this message translates to:
  /// **'Reseñas'**
  String get reviewsTitle;

  /// No description provided for @seeAllReviews.
  ///
  /// In es, this message translates to:
  /// **'Ver las {count}'**
  String seeAllReviews(int count);

  /// No description provided for @stylistReviewsSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Reseñas de {name}'**
  String stylistReviewsSheetTitle(String name);

  /// No description provided for @favoriteTag.
  ///
  /// In es, this message translates to:
  /// **'Favorita'**
  String get favoriteTag;

  /// No description provided for @viewProfile.
  ///
  /// In es, this message translates to:
  /// **'Ver perfil'**
  String get viewProfile;

  /// No description provided for @seniorLabel.
  ///
  /// In es, this message translates to:
  /// **'senior'**
  String get seniorLabel;

  /// No description provided for @step1Name.
  ///
  /// In es, this message translates to:
  /// **'Servicio'**
  String get step1Name;

  /// No description provided for @step2Name.
  ///
  /// In es, this message translates to:
  /// **'Estilista'**
  String get step2Name;

  /// No description provided for @step3Name.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora'**
  String get step3Name;

  /// No description provided for @step4Name.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get step4Name;

  /// No description provided for @bookingFlowSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Reserva tu cita'**
  String get bookingFlowSubtitle;

  /// No description provided for @rescheduleFlowSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Reprogramar cita'**
  String get rescheduleFlowSubtitle;

  /// No description provided for @step1Title.
  ///
  /// In es, this message translates to:
  /// **'Elige tu servicio'**
  String get step1Title;

  /// No description provided for @step1LeadDefault.
  ///
  /// In es, this message translates to:
  /// **'Toca un servicio para ver sus extras.'**
  String get step1LeadDefault;

  /// No description provided for @step1LeadLocked.
  ///
  /// In es, this message translates to:
  /// **'Servicios que realiza {name}.'**
  String step1LeadLocked(String name);

  /// No description provided for @withStylistChip.
  ///
  /// In es, this message translates to:
  /// **'Con {name}'**
  String withStylistChip(String name);

  /// No description provided for @step2Title.
  ///
  /// In es, this message translates to:
  /// **'Elige a tu estilista'**
  String get step2Title;

  /// No description provided for @step2Lead.
  ///
  /// In es, this message translates to:
  /// **'Precios para {service}{withExtras}. La tarifa cambia según la experiencia.'**
  String step2Lead(String service, String withExtras);

  /// No description provided for @withExtrasSuffix.
  ///
  /// In es, this message translates to:
  /// **' con extras'**
  String get withExtrasSuffix;

  /// No description provided for @anyStylistTitle.
  ///
  /// In es, this message translates to:
  /// **'Cualquier estilista'**
  String get anyStylistTitle;

  /// No description provided for @anyStylistSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te asignamos a quien esté libre. Más horas disponibles.'**
  String get anyStylistSubtitle;

  /// No description provided for @anyStylistLower.
  ///
  /// In es, this message translates to:
  /// **'cualquier estilista'**
  String get anyStylistLower;

  /// No description provided for @step3Title.
  ///
  /// In es, this message translates to:
  /// **'Elige fecha y hora'**
  String get step3Title;

  /// No description provided for @step3LeadAny.
  ///
  /// In es, this message translates to:
  /// **'Horas libres de todo el equipo. Duración: {duration}.'**
  String step3LeadAny(String duration);

  /// No description provided for @step3LeadStylist.
  ///
  /// In es, this message translates to:
  /// **'Horas libres de {name}. Duración: {duration}.'**
  String step3LeadStylist(String name, String duration);

  /// No description provided for @currentAppointmentBanner.
  ///
  /// In es, this message translates to:
  /// **'Tu cita actual: '**
  String get currentAppointmentBanner;

  /// No description provided for @seeCalendar.
  ///
  /// In es, this message translates to:
  /// **'Ver calendario'**
  String get seeCalendar;

  /// No description provided for @todayLabel.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get todayLabel;

  /// No description provided for @tomorrowLabel.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get tomorrowLabel;

  /// No description provided for @morningTitle.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get morningTitle;

  /// No description provided for @afternoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarde'**
  String get afternoonTitle;

  /// No description provided for @eveningTitle.
  ///
  /// In es, this message translates to:
  /// **'Noche'**
  String get eveningTitle;

  /// No description provided for @slotsCountOne.
  ///
  /// In es, this message translates to:
  /// **'1 hora'**
  String get slotsCountOne;

  /// No description provided for @slotsCountMany.
  ///
  /// In es, this message translates to:
  /// **'{count} horas'**
  String slotsCountMany(int count);

  /// No description provided for @legendMostRequested.
  ///
  /// In es, this message translates to:
  /// **'Más pedida'**
  String get legendMostRequested;

  /// No description provided for @legendLastSpot.
  ///
  /// In es, this message translates to:
  /// **'Último cupo'**
  String get legendLastSpot;

  /// No description provided for @legendFreeSlots.
  ///
  /// In es, this message translates to:
  /// **'Horas libres'**
  String get legendFreeSlots;

  /// No description provided for @legendFewSlots.
  ///
  /// In es, this message translates to:
  /// **'Pocas horas'**
  String get legendFewSlots;

  /// No description provided for @legendClosedOrFull.
  ///
  /// In es, this message translates to:
  /// **'Cerrado o lleno'**
  String get legendClosedOrFull;

  /// No description provided for @noSlotsTitle.
  ///
  /// In es, this message translates to:
  /// **'No quedan horas el {date}'**
  String noSlotsTitle(String date);

  /// No description provided for @noSlotsTeamSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Todo el equipo está ocupado ese día. Prueba otra fecha o únete a la lista de espera.'**
  String get noSlotsTeamSubtitle;

  /// No description provided for @noSlotsStylistSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{name} tiene la agenda llena ese día. Prueba otra fecha o únete a la lista de espera.'**
  String noSlotsStylistSubtitle(String name);

  /// No description provided for @altDayChip.
  ///
  /// In es, this message translates to:
  /// **'{date} · {count} horas'**
  String altDayChip(String date, int count);

  /// No description provided for @seeSlotsAnyStylist.
  ///
  /// In es, this message translates to:
  /// **'Ver horas con cualquier estilista'**
  String get seeSlotsAnyStylist;

  /// No description provided for @notifyMeWaitlist.
  ///
  /// In es, this message translates to:
  /// **'Avísame si se libera'**
  String get notifyMeWaitlist;

  /// No description provided for @calendarSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una fecha'**
  String get calendarSheetTitle;

  /// No description provided for @calendarSheetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Los días sin punto no tienen horas libres.'**
  String get calendarSheetSubtitle;

  /// No description provided for @waitlistTitle.
  ///
  /// In es, this message translates to:
  /// **'Lista de espera'**
  String get waitlistTitle;

  /// No description provided for @waitlistSubtitleAny.
  ///
  /// In es, this message translates to:
  /// **'Te escribimos por WhatsApp si se libera una hora el {date}.'**
  String waitlistSubtitleAny(String date);

  /// No description provided for @waitlistSubtitleStylist.
  ///
  /// In es, this message translates to:
  /// **'Te escribimos por WhatsApp si se libera una hora el {date} con {name}.'**
  String waitlistSubtitleStylist(String date, String name);

  /// No description provided for @waitlistQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿En qué momento te viene mejor?'**
  String get waitlistQuestion;

  /// No description provided for @waitlistAnyTime.
  ///
  /// In es, this message translates to:
  /// **'Cualquier hora'**
  String get waitlistAnyTime;

  /// No description provided for @joinWaitlistAction.
  ///
  /// In es, this message translates to:
  /// **'Unirme a la lista'**
  String get joinWaitlistAction;

  /// No description provided for @notNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notNow;

  /// No description provided for @almostThereBanner.
  ///
  /// In es, this message translates to:
  /// **'¡Ya casi! Revisa tu reserva'**
  String get almostThereBanner;

  /// No description provided for @stylistLabel.
  ///
  /// In es, this message translates to:
  /// **'Estilista'**
  String get stylistLabel;

  /// No description provided for @assignedBadge.
  ///
  /// In es, this message translates to:
  /// **'asignada'**
  String get assignedBadge;

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get timeLabel;

  /// No description provided for @durationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get durationLabel;

  /// No description provided for @totalToPayAtSalon.
  ///
  /// In es, this message translates to:
  /// **'Total a pagar en el salón'**
  String get totalToPayAtSalon;

  /// No description provided for @noteForStylistTitle.
  ///
  /// In es, this message translates to:
  /// **'Nota para {name}'**
  String noteForStylistTitle(String name);

  /// No description provided for @optionalTag.
  ///
  /// In es, this message translates to:
  /// **'(opcional)'**
  String get optionalTag;

  /// No description provided for @notePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Referencias, sensibilidad del cuero cabelludo o lo que quieras que sepa.'**
  String get notePlaceholder;

  /// No description provided for @guaranteeCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de garantía'**
  String get guaranteeCardTitle;

  /// No description provided for @guaranteeCardSubEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega una tarjeta. No cobramos nada ahora.'**
  String get guaranteeCardSubEmpty;

  /// No description provided for @guaranteeCardSubSelected.
  ///
  /// In es, this message translates to:
  /// **'{brand} •••• {last4} · Cambiar'**
  String guaranteeCardSubSelected(String brand, String last4);

  /// No description provided for @guaranteeLockNote.
  ///
  /// In es, this message translates to:
  /// **'No cobramos nada ahora. Pagas en el salón, después de tu cita. Cambia o cancela gratis hasta 24 horas antes. '**
  String get guaranteeLockNote;

  /// No description provided for @viewPolicyLink.
  ///
  /// In es, this message translates to:
  /// **'Ver política'**
  String get viewPolicyLink;

  /// No description provided for @noChargesNowTrust.
  ///
  /// In es, this message translates to:
  /// **'Sin cobros ahora · Confirmación al instante'**
  String get noChargesNowTrust;

  /// No description provided for @reviewChangeAction.
  ///
  /// In es, this message translates to:
  /// **'Revisar cambio'**
  String get reviewChangeAction;

  /// No description provided for @slideToConfirmBooking.
  ///
  /// In es, this message translates to:
  /// **'Desliza para confirmar · {price}'**
  String slideToConfirmBooking(String price);

  /// No description provided for @confirmingBooking.
  ///
  /// In es, this message translates to:
  /// **'Confirmando tu cita…'**
  String get confirmingBooking;

  /// No description provided for @bookingConfirmedFlash.
  ///
  /// In es, this message translates to:
  /// **'¡Reserva confirmada!'**
  String get bookingConfirmedFlash;

  /// No description provided for @slideToConfirmReschedule.
  ///
  /// In es, this message translates to:
  /// **'Desliza para confirmar el cambio'**
  String get slideToConfirmReschedule;

  /// No description provided for @savingChange.
  ///
  /// In es, this message translates to:
  /// **'Guardando el cambio…'**
  String get savingChange;

  /// No description provided for @appointmentRescheduledFlash.
  ///
  /// In es, this message translates to:
  /// **'¡Cita reprogramada!'**
  String get appointmentRescheduledFlash;

  /// No description provided for @slideToConfirmCancel.
  ///
  /// In es, this message translates to:
  /// **'Desliza para cancelar la cita'**
  String get slideToConfirmCancel;

  /// No description provided for @cancellingAppointment.
  ///
  /// In es, this message translates to:
  /// **'Cancelando…'**
  String get cancellingAppointment;

  /// No description provided for @appointmentCancelledFlash.
  ///
  /// In es, this message translates to:
  /// **'Cita cancelada'**
  String get appointmentCancelledFlash;

  /// No description provided for @slideSemanticsHint.
  ///
  /// In es, this message translates to:
  /// **'{label}. Desliza hacia la derecha o presiona Enter.'**
  String slideSemanticsHint(String label);

  /// No description provided for @howToContinueTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres continuar?'**
  String get howToContinueTitle;

  /// No description provided for @howToContinueSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para confirmar necesitamos saber quién viene.'**
  String get howToContinueSubtitle;

  /// No description provided for @continueAsGuest.
  ///
  /// In es, this message translates to:
  /// **'Continuar como invitado'**
  String get continueAsGuest;

  /// No description provided for @accountBenefitNote.
  ///
  /// In es, this message translates to:
  /// **'Con una cuenta ves, cambias y repites tus citas desde la app.'**
  String get accountBenefitNote;

  /// No description provided for @yourDataTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get yourDataTitle;

  /// No description provided for @yourDataSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos la confirmación y los recordatorios aquí.'**
  String get yourDataSubtitle;

  /// No description provided for @saveAndContinue.
  ///
  /// In es, this message translates to:
  /// **'Guardar y continuar'**
  String get saveAndContinue;

  /// No description provided for @addCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar tarjeta'**
  String get addCardTitle;

  /// No description provided for @addCardSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Solo como garantía. No cobramos nada ahora.'**
  String get addCardSubtitle;

  /// No description provided for @cardNumberPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Número de tarjeta'**
  String get cardNumberPlaceholder;

  /// No description provided for @cardExpiryPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'MM/AA'**
  String get cardExpiryPlaceholder;

  /// No description provided for @cardCvvPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'CVV'**
  String get cardCvvPlaceholder;

  /// No description provided for @cardHolderPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Nombre en la tarjeta'**
  String get cardHolderPlaceholder;

  /// No description provided for @saveCardAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar tarjeta'**
  String get saveCardAction;

  /// No description provided for @cardEncryptedNote.
  ///
  /// In es, this message translates to:
  /// **'Cifrada. No guardamos el CVV.'**
  String get cardEncryptedNote;

  /// No description provided for @cardNumberError.
  ///
  /// In es, this message translates to:
  /// **'Revisa el número de la tarjeta.'**
  String get cardNumberError;

  /// No description provided for @cardExpiryError.
  ///
  /// In es, this message translates to:
  /// **'La fecha debe ser MM/AA y no estar vencida.'**
  String get cardExpiryError;

  /// No description provided for @cardCvvError.
  ///
  /// In es, this message translates to:
  /// **'El CVV tiene 3 o 4 dígitos.'**
  String get cardCvvError;

  /// No description provided for @pickCardSubtitle.
  ///
  /// In es, this message translates to:
  /// **'No se cobra nada ahora. Solo se usa si no asistes o cancelas tarde.'**
  String get pickCardSubtitle;

  /// No description provided for @selectedBadge.
  ///
  /// In es, this message translates to:
  /// **'Elegida'**
  String get selectedBadge;

  /// No description provided for @addAnotherCard.
  ///
  /// In es, this message translates to:
  /// **'Agregar otra tarjeta'**
  String get addAnotherCard;

  /// No description provided for @expiresLabel.
  ///
  /// In es, this message translates to:
  /// **'Vence {expiry}'**
  String expiresLabel(String expiry);

  /// No description provided for @slotTakenTitle.
  ///
  /// In es, this message translates to:
  /// **'Esa hora se acaba de ocupar'**
  String get slotTakenTitle;

  /// No description provided for @slotTakenWithAlts.
  ///
  /// In es, this message translates to:
  /// **'Alguien reservó las {time} del {date} hace un momento. Estas son las horas más cercanas:'**
  String slotTakenWithAlts(String time, String date);

  /// No description provided for @slotTakenNoAlts.
  ///
  /// In es, this message translates to:
  /// **'Alguien reservó las {time} del {date} y no quedan más horas ese día.'**
  String slotTakenNoAlts(String time, String date);

  /// No description provided for @chooseAnotherDayOrTime.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro día u hora'**
  String get chooseAnotherDayOrTime;

  /// No description provided for @chooseAnotherDay.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro día'**
  String get chooseAnotherDay;

  /// No description provided for @bookingDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo listo'**
  String get bookingDoneTitle;

  /// No description provided for @bookingDoneSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cita está confirmada.\nTe enviamos el detalle por WhatsApp y correo.'**
  String get bookingDoneSubtitle;

  /// No description provided for @placeLabel.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get placeLabel;

  /// No description provided for @salonLocationShort.
  ///
  /// In es, this message translates to:
  /// **'Barranco, Lima'**
  String get salonLocationShort;

  /// No description provided for @payAtSalonLabel.
  ///
  /// In es, this message translates to:
  /// **'Pagas en el salón'**
  String get payAtSalonLabel;

  /// No description provided for @addToCalendarAction.
  ///
  /// In es, this message translates to:
  /// **'Añadir al calendario'**
  String get addToCalendarAction;

  /// No description provided for @viewOrRescheduleAction.
  ///
  /// In es, this message translates to:
  /// **'Ver o reprogramar'**
  String get viewOrRescheduleAction;

  /// No description provided for @backToHomeAction.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get backToHomeAction;

  /// No description provided for @countdownPrefix.
  ///
  /// In es, this message translates to:
  /// **'Te llevamos al inicio en '**
  String get countdownPrefix;

  /// No description provided for @secondSingular.
  ///
  /// In es, this message translates to:
  /// **'segundo'**
  String get secondSingular;

  /// No description provided for @secondsPlural.
  ///
  /// In es, this message translates to:
  /// **'segundos'**
  String get secondsPlural;

  /// No description provided for @stayHereAction.
  ///
  /// In es, this message translates to:
  /// **'Quedarme'**
  String get stayHereAction;

  /// No description provided for @myAppointmentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis citas'**
  String get myAppointmentsTitle;

  /// No description provided for @upcomingTab.
  ///
  /// In es, this message translates to:
  /// **'Próximas'**
  String get upcomingTab;

  /// No description provided for @pastTab.
  ///
  /// In es, this message translates to:
  /// **'Pasadas'**
  String get pastTab;

  /// No description provided for @statusConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get statusConfirmed;

  /// No description provided for @statusRescheduled.
  ///
  /// In es, this message translates to:
  /// **'Reprogramada'**
  String get statusRescheduled;

  /// No description provided for @statusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get statusCompleted;

  /// No description provided for @rateAction.
  ///
  /// In es, this message translates to:
  /// **'Calificar'**
  String get rateAction;

  /// No description provided for @bookAgainAction.
  ///
  /// In es, this message translates to:
  /// **'Reservar de nuevo'**
  String get bookAgainAction;

  /// No description provided for @noUpcomingTitle.
  ///
  /// In es, this message translates to:
  /// **'No tienes citas próximas'**
  String get noUpcomingTitle;

  /// No description provided for @noUpcomingSubLogged.
  ///
  /// In es, this message translates to:
  /// **'Reserva tu próximo momento en Maison Nácar.'**
  String get noUpcomingSubLogged;

  /// No description provided for @noUpcomingSubGuest.
  ///
  /// In es, this message translates to:
  /// **'Reserva como invitado o inicia sesión para ver tus citas.'**
  String get noUpcomingSubGuest;

  /// No description provided for @bookAppointmentAction.
  ///
  /// In es, this message translates to:
  /// **'Reservar cita'**
  String get bookAppointmentAction;

  /// No description provided for @noPastTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay visitas pasadas'**
  String get noPastTitle;

  /// No description provided for @noPastSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tus citas anteriores para calificarlas o repetirlas.'**
  String get noPastSubtitle;

  /// No description provided for @yourAppointmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cita'**
  String get yourAppointmentTitle;

  /// No description provided for @extrasLabel.
  ///
  /// In es, this message translates to:
  /// **'Extras'**
  String get extrasLabel;

  /// No description provided for @codeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get codeLabel;

  /// No description provided for @yourNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu nota: «{note}»'**
  String yourNoteLabel(String note);

  /// No description provided for @salonAddressFull.
  ///
  /// In es, this message translates to:
  /// **'Av. San Martín 512, Barranco, Lima'**
  String get salonAddressFull;

  /// No description provided for @salonAddressShort.
  ///
  /// In es, this message translates to:
  /// **'Av. San Martín 512, Barranco'**
  String get salonAddressShort;

  /// No description provided for @salonAddressRef.
  ///
  /// In es, this message translates to:
  /// **'A dos cuadras del Parque Municipal'**
  String get salonAddressRef;

  /// No description provided for @directionsAction.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar'**
  String get directionsAction;

  /// No description provided for @calendarAction.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get calendarAction;

  /// No description provided for @whatsappAction.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get whatsappAction;

  /// No description provided for @callAction.
  ///
  /// In es, this message translates to:
  /// **'Llamar'**
  String get callAction;

  /// No description provided for @emailAction.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get emailAction;

  /// No description provided for @rescheduleAction.
  ///
  /// In es, this message translates to:
  /// **'Reprogramar'**
  String get rescheduleAction;

  /// No description provided for @cancelAppointmentAction.
  ///
  /// In es, this message translates to:
  /// **'Cancelar cita'**
  String get cancelAppointmentAction;

  /// No description provided for @cancelPolicyLateNote.
  ///
  /// In es, this message translates to:
  /// **'Faltan menos de 24 horas: cambiar o cancelar ahora tiene un costo de S/ 50.'**
  String get cancelPolicyLateNote;

  /// No description provided for @cancelPolicyFreeUntil.
  ///
  /// In es, this message translates to:
  /// **'Cambia o cancela gratis hasta el {date} a las {time}.'**
  String cancelPolicyFreeUntil(String date, String time);

  /// No description provided for @yourRatingLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu calificación'**
  String get yourRatingLabel;

  /// No description provided for @rateVisitAction.
  ///
  /// In es, this message translates to:
  /// **'Calificar visita'**
  String get rateVisitAction;

  /// No description provided for @repeatThisAppointmentAction.
  ///
  /// In es, this message translates to:
  /// **'Repetir esta cita'**
  String get repeatThisAppointmentAction;

  /// No description provided for @rescheduleSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cambiamos tu cita?'**
  String get rescheduleSheetTitle;

  /// No description provided for @beforeLabel.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get beforeLabel;

  /// No description provided for @nowLabel.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get nowLabel;

  /// No description provided for @rescheduleLateWarning.
  ///
  /// In es, this message translates to:
  /// **'Faltan menos de 24 horas para tu cita. Este cambio tiene un costo de S/ 50 que se paga en el salón.'**
  String get rescheduleLateWarning;

  /// No description provided for @rescheduleFreeOk.
  ///
  /// In es, this message translates to:
  /// **'Sin costo: faltan más de 24 horas para tu cita.'**
  String get rescheduleFreeOk;

  /// No description provided for @chooseAnotherTime.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra hora'**
  String get chooseAnotherTime;

  /// No description provided for @cancelSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar tu cita?'**
  String get cancelSheetTitle;

  /// No description provided for @cancelLateWarning.
  ///
  /// In es, this message translates to:
  /// **'Faltan menos de 24 horas. Si cancelas, cobraremos S/ 50 a tu tarjeta de garantía. ¿Prefieres reprogramar?'**
  String get cancelLateWarning;

  /// No description provided for @cancelFreeOk.
  ///
  /// In es, this message translates to:
  /// **'Cancelación sin costo: faltan más de 24 horas.'**
  String get cancelFreeOk;

  /// No description provided for @cancelReasonQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Nos cuentas por qué? (opcional)'**
  String get cancelReasonQuestion;

  /// No description provided for @cancelReason1.
  ///
  /// In es, this message translates to:
  /// **'No puedo asistir'**
  String get cancelReason1;

  /// No description provided for @cancelReason2.
  ///
  /// In es, this message translates to:
  /// **'Encontré otra hora'**
  String get cancelReason2;

  /// No description provided for @cancelReason3.
  ///
  /// In es, this message translates to:
  /// **'Me siento mal'**
  String get cancelReason3;

  /// No description provided for @cancelReason4.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get cancelReason4;

  /// No description provided for @betterRescheduleAction.
  ///
  /// In es, this message translates to:
  /// **'Mejor reprogramar'**
  String get betterRescheduleAction;

  /// No description provided for @keepMyAppointmentAction.
  ///
  /// In es, this message translates to:
  /// **'Mantener mi cita'**
  String get keepMyAppointmentAction;

  /// No description provided for @rateScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Califica tu visita'**
  String get rateScreenTitle;

  /// No description provided for @howWasItWith.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te fue con {name}?'**
  String howWasItWith(String name);

  /// No description provided for @ratingLabel1.
  ///
  /// In es, this message translates to:
  /// **'No fue lo que esperaba'**
  String get ratingLabel1;

  /// No description provided for @ratingLabel2.
  ///
  /// In es, this message translates to:
  /// **'Puede mejorar'**
  String get ratingLabel2;

  /// No description provided for @ratingLabel3.
  ///
  /// In es, this message translates to:
  /// **'Estuvo bien'**
  String get ratingLabel3;

  /// No description provided for @ratingLabel4.
  ///
  /// In es, this message translates to:
  /// **'Muy buena'**
  String get ratingLabel4;

  /// No description provided for @ratingLabel5.
  ///
  /// In es, this message translates to:
  /// **'¡Me encantó!'**
  String get ratingLabel5;

  /// No description provided for @whatWouldYouHighlight.
  ///
  /// In es, this message translates to:
  /// **'¿Qué destacarías?'**
  String get whatWouldYouHighlight;

  /// No description provided for @reviewTagResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get reviewTagResult;

  /// No description provided for @reviewTagPunctuality.
  ///
  /// In es, this message translates to:
  /// **'Puntualidad'**
  String get reviewTagPunctuality;

  /// No description provided for @reviewTagCare.
  ///
  /// In es, this message translates to:
  /// **'Trato'**
  String get reviewTagCare;

  /// No description provided for @reviewTagCleanliness.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get reviewTagCleanliness;

  /// No description provided for @reviewTagAmbience.
  ///
  /// In es, this message translates to:
  /// **'Ambiente'**
  String get reviewTagAmbience;

  /// No description provided for @reviewTagAdvice.
  ///
  /// In es, this message translates to:
  /// **'Asesoría'**
  String get reviewTagAdvice;

  /// No description provided for @tellUsMoreOptional.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos más (opcional)'**
  String get tellUsMoreOptional;

  /// No description provided for @submitRatingAction.
  ///
  /// In es, this message translates to:
  /// **'Enviar calificación'**
  String get submitRatingAction;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @guestLabel.
  ///
  /// In es, this message translates to:
  /// **'Invitada'**
  String get guestLabel;

  /// No description provided for @guestProfileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para guardar tus citas y favoritas.'**
  String get guestProfileSubtitle;

  /// No description provided for @statAppointments.
  ///
  /// In es, this message translates to:
  /// **'citas'**
  String get statAppointments;

  /// No description provided for @statFavorites.
  ///
  /// In es, this message translates to:
  /// **'favoritas'**
  String get statFavorites;

  /// No description provided for @statReviews.
  ///
  /// In es, this message translates to:
  /// **'reseñas'**
  String get statReviews;

  /// No description provided for @myDataRow.
  ///
  /// In es, this message translates to:
  /// **'Mis datos'**
  String get myDataRow;

  /// No description provided for @nameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nameLabel;

  /// No description provided for @phoneChangeVerificationNote.
  ///
  /// In es, this message translates to:
  /// **'Para cambiar tu celular te enviaremos un código de verificación.'**
  String get phoneChangeVerificationNote;

  /// No description provided for @favoriteStylistsRow.
  ///
  /// In es, this message translates to:
  /// **'Estilistas favoritas'**
  String get favoriteStylistsRow;

  /// No description provided for @guaranteeCardsRow.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas de garantía'**
  String get guaranteeCardsRow;

  /// No description provided for @noneLabel.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get noneLabel;

  /// No description provided for @reminder1DayTitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio un día antes'**
  String get reminder1DayTitle;

  /// No description provided for @reminder1DaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Por WhatsApp y notificación'**
  String get reminder1DaySubtitle;

  /// No description provided for @reminder2HoursTitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio dos horas antes'**
  String get reminder2HoursTitle;

  /// No description provided for @reminder2HoursSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para que llegues a tiempo'**
  String get reminder2HoursSubtitle;

  /// No description provided for @promotionsPrefTitle.
  ///
  /// In es, this message translates to:
  /// **'Promociones'**
  String get promotionsPrefTitle;

  /// No description provided for @promotionsPrefSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Una o dos al mes, como mucho'**
  String get promotionsPrefSubtitle;

  /// No description provided for @theSalonRow.
  ///
  /// In es, this message translates to:
  /// **'El salón'**
  String get theSalonRow;

  /// No description provided for @theSalonSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Dirección, horario y reglas'**
  String get theSalonSubtitle;

  /// No description provided for @cancellationPolicyRow.
  ///
  /// In es, this message translates to:
  /// **'Política de cancelación'**
  String get cancellationPolicyRow;

  /// No description provided for @whatsappHelpRow.
  ///
  /// In es, this message translates to:
  /// **'Ayuda por WhatsApp'**
  String get whatsappHelpRow;

  /// No description provided for @logoutRow.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logoutRow;

  /// No description provided for @versionFooter.
  ///
  /// In es, this message translates to:
  /// **'Maison Nácar · versión 1.0'**
  String get versionFooter;

  /// No description provided for @cardsScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get cardsScreenTitle;

  /// No description provided for @defaultCardBadge.
  ///
  /// In es, this message translates to:
  /// **'Predeterminada'**
  String get defaultCardBadge;

  /// No description provided for @useThisCardBadge.
  ///
  /// In es, this message translates to:
  /// **'Usar esta'**
  String get useThisCardBadge;

  /// No description provided for @noCardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin tarjetas'**
  String get noCardsTitle;

  /// No description provided for @noCardsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Agrega una para reservar. No cobramos nada ahora.'**
  String get noCardsSubtitle;

  /// No description provided for @cardsGuaranteeExplanation.
  ///
  /// In es, this message translates to:
  /// **'Tu tarjeta solo queda como garantía de la reserva. Pagas en el salón, después de tu cita. Solo cobramos S/ 50 si no asistes o cancelas con menos de 24 horas.'**
  String get cardsGuaranteeExplanation;

  /// No description provided for @notificationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificationsTitle;

  /// No description provided for @markAllAsRead.
  ///
  /// In es, this message translates to:
  /// **'Marcar todo como leído'**
  String get markAllAsRead;

  /// No description provided for @allCaughtUpTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo al día'**
  String get allCaughtUpTitle;

  /// No description provided for @allCaughtUpSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tus recordatorios y novedades.'**
  String get allCaughtUpSubtitle;

  /// No description provided for @scheduleTitle.
  ///
  /// In es, this message translates to:
  /// **'Horario'**
  String get scheduleTitle;

  /// No description provided for @openTodayBadge.
  ///
  /// In es, this message translates to:
  /// **'Abierto hoy'**
  String get openTodayBadge;

  /// No description provided for @closedTodayBadge.
  ///
  /// In es, this message translates to:
  /// **'Cerrado hoy'**
  String get closedTodayBadge;

  /// No description provided for @scheduleMonFri.
  ///
  /// In es, this message translates to:
  /// **'Lunes a viernes'**
  String get scheduleMonFri;

  /// No description provided for @scheduleMonFriHours.
  ///
  /// In es, this message translates to:
  /// **'9:00 – 20:00'**
  String get scheduleMonFriHours;

  /// No description provided for @scheduleSat.
  ///
  /// In es, this message translates to:
  /// **'Sábado'**
  String get scheduleSat;

  /// No description provided for @scheduleSatHours.
  ///
  /// In es, this message translates to:
  /// **'9:00 – 18:00'**
  String get scheduleSatHours;

  /// No description provided for @scheduleSun.
  ///
  /// In es, this message translates to:
  /// **'Domingo'**
  String get scheduleSun;

  /// No description provided for @scheduleSunClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get scheduleSunClosed;

  /// No description provided for @contactTitle.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get contactTitle;

  /// No description provided for @beforeYourVisitTitle.
  ///
  /// In es, this message translates to:
  /// **'Antes de tu visita'**
  String get beforeYourVisitTitle;

  /// No description provided for @salonRule1.
  ///
  /// In es, this message translates to:
  /// **'Llega 10 minutos antes para tu bebida de bienvenida.'**
  String get salonRule1;

  /// No description provided for @salonRule2.
  ///
  /// In es, this message translates to:
  /// **'Tolerancia de 15 minutos; después la cita puede acortarse.'**
  String get salonRule2;

  /// No description provided for @salonRule3.
  ///
  /// In es, this message translates to:
  /// **'Cambia o cancela gratis hasta 24 horas antes.'**
  String get salonRule3;

  /// No description provided for @salonRule4.
  ///
  /// In es, this message translates to:
  /// **'Pagas al final con tarjeta, Yape o efectivo.'**
  String get salonRule4;

  /// No description provided for @favoritesScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus favoritas'**
  String get favoritesScreenTitle;

  /// No description provided for @noFavoritesTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritas'**
  String get noFavoritesTitle;

  /// No description provided for @noFavoritesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón en el perfil de una estilista para guardarla aquí.'**
  String get noFavoritesSubtitle;

  /// No description provided for @meetTheTeamAction.
  ///
  /// In es, this message translates to:
  /// **'Conocer al equipo'**
  String get meetTheTeamAction;

  /// No description provided for @offlineTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get offlineTitle;

  /// No description provided for @offlineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu internet. Tus citas guardadas siguen disponibles cuando vuelvas.'**
  String get offlineSubtitle;

  /// No description provided for @policySheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Política de cancelación'**
  String get policySheetTitle;

  /// No description provided for @policySheetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para cuidar el tiempo de nuestras estilistas.'**
  String get policySheetSubtitle;

  /// No description provided for @policyRule1Bold.
  ///
  /// In es, this message translates to:
  /// **'Gratis hasta 24 horas antes.'**
  String get policyRule1Bold;

  /// No description provided for @policyRule1Text.
  ///
  /// In es, this message translates to:
  /// **' Cambia o cancela desde Mis citas sin costo.'**
  String get policyRule1Text;

  /// No description provided for @policyRule2Bold.
  ///
  /// In es, this message translates to:
  /// **'Menos de 24 horas o inasistencia:'**
  String get policyRule2Bold;

  /// No description provided for @policyRule2Text.
  ///
  /// In es, this message translates to:
  /// **' cobramos S/ 50 a tu tarjeta de garantía.'**
  String get policyRule2Text;

  /// No description provided for @policyRule3Bold.
  ///
  /// In es, this message translates to:
  /// **'Tolerancia de 15 minutos.'**
  String get policyRule3Bold;

  /// No description provided for @policyRule3Text.
  ///
  /// In es, this message translates to:
  /// **' Después, la cita puede acortarse o reprogramarse.'**
  String get policyRule3Text;

  /// No description provided for @policyRule4Bold.
  ///
  /// In es, this message translates to:
  /// **'El pago es en el salón,'**
  String get policyRule4Bold;

  /// No description provided for @policyRule4Text.
  ///
  /// In es, this message translates to:
  /// **' con tarjeta, Yape o efectivo, después de tu servicio.'**
  String get policyRule4Text;

  /// No description provided for @toastLoginCheckCredentials.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo y tu contraseña.'**
  String get toastLoginCheckCredentials;

  /// No description provided for @toastLoggedIn.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada.'**
  String get toastLoggedIn;

  /// No description provided for @toastLoggedInConfirmBooking.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada. Confirma tu reserva.'**
  String get toastLoggedInConfirmBooking;

  /// No description provided for @toastLoggedInWithProvider.
  ///
  /// In es, this message translates to:
  /// **'Entraste con {provider}.'**
  String toastLoggedInWithProvider(String provider);

  /// No description provided for @toastPhoneValidation.
  ///
  /// In es, this message translates to:
  /// **'El celular debe tener 9 dígitos y empezar con 9.'**
  String get toastPhoneValidation;

  /// No description provided for @toastCompleteMarkedFields.
  ///
  /// In es, this message translates to:
  /// **'Completa los campos marcados.'**
  String get toastCompleteMarkedFields;

  /// No description provided for @toastAcceptTerms.
  ///
  /// In es, this message translates to:
  /// **'Acepta los términos para crear tu cuenta.'**
  String get toastAcceptTerms;

  /// No description provided for @toastAccountCreated.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada. ¡Bienvenido, {name}!'**
  String toastAccountCreated(String name);

  /// No description provided for @toastNewCodeSent.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un código nuevo.'**
  String get toastNewCodeSent;

  /// No description provided for @toastValidEmail.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido.'**
  String get toastValidEmail;

  /// No description provided for @toastPasswordRequirements.
  ///
  /// In es, this message translates to:
  /// **'La contraseña necesita 8 caracteres, una mayúscula y un número.'**
  String get toastPasswordRequirements;

  /// No description provided for @toastPasswordsMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get toastPasswordsMismatch;

  /// No description provided for @toastPasswordUpdated.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada. Ya puedes iniciar sesión.'**
  String get toastPasswordUpdated;

  /// No description provided for @toastFavoriteAdded.
  ///
  /// In es, this message translates to:
  /// **'{name} está en tus favoritas.'**
  String toastFavoriteAdded(String name);

  /// No description provided for @toastFavoriteRemoved.
  ///
  /// In es, this message translates to:
  /// **'Quitaste a {name} de tus favoritas.'**
  String toastFavoriteRemoved(String name);

  /// No description provided for @toastNowSeeingAllTeamSlots.
  ///
  /// In es, this message translates to:
  /// **'Ahora ves las horas de todo el equipo.'**
  String get toastNowSeeingAllTeamSlots;

  /// No description provided for @toastSlideToRightHint.
  ///
  /// In es, this message translates to:
  /// **'Desliza el botón hacia la derecha para confirmar.'**
  String get toastSlideToRightHint;

  /// No description provided for @toastAddGuaranteeCardToConfirm.
  ///
  /// In es, this message translates to:
  /// **'Agrega una tarjeta de garantía para confirmar.'**
  String get toastAddGuaranteeCardToConfirm;

  /// No description provided for @toastTimeChangedReviewConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cambiamos tu hora a las {time}. Revisa y confirma.'**
  String toastTimeChangedReviewConfirm(String time);

  /// No description provided for @toastWaitlistJoined.
  ///
  /// In es, this message translates to:
  /// **'Listo. Te avisaremos si se libera una hora.'**
  String get toastWaitlistJoined;

  /// No description provided for @toastLoginToConfirm.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para confirmar tu reserva.'**
  String get toastLoginToConfirm;

  /// No description provided for @toastCardSaved.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta guardada como garantía.'**
  String get toastCardSaved;

  /// No description provided for @toastCardUpdated.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta actualizada.'**
  String get toastCardUpdated;

  /// No description provided for @toastDefaultCardUpdated.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta predeterminada actualizada.'**
  String get toastDefaultCardUpdated;

  /// No description provided for @toastNewAppointmentOnHome.
  ///
  /// In es, this message translates to:
  /// **'Tu nueva cita ya aparece en tu inicio.'**
  String get toastNewAppointmentOnHome;

  /// No description provided for @toastStayingOnDone.
  ///
  /// In es, this message translates to:
  /// **'Te quedas aquí. Vuelve al inicio cuando quieras.'**
  String get toastStayingOnDone;

  /// No description provided for @toastAddedToCalendar.
  ///
  /// In es, this message translates to:
  /// **'Añadido a tu calendario, con aviso un día antes.'**
  String get toastAddedToCalendar;

  /// No description provided for @toastOpeningMaps.
  ///
  /// In es, this message translates to:
  /// **'Abriendo Google Maps con la ruta al salón.'**
  String get toastOpeningMaps;

  /// No description provided for @toastOpeningWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Abriendo WhatsApp con Maison Nácar.'**
  String get toastOpeningWhatsapp;

  /// No description provided for @toastCallingSalon.
  ///
  /// In es, this message translates to:
  /// **'Llamando al 01 247 5512.'**
  String get toastCallingSalon;

  /// No description provided for @toastOpeningEmail.
  ///
  /// In es, this message translates to:
  /// **'Abriendo tu correo: hola@maisonnacar.pe'**
  String get toastOpeningEmail;

  /// No description provided for @toastAppointmentRescheduled.
  ///
  /// In es, this message translates to:
  /// **'Listo. Tu cita ahora es el {date} a las {time}.'**
  String toastAppointmentRescheduled(String date, String time);

  /// No description provided for @toastAppointmentCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cita cancelada. Te enviamos la confirmación.'**
  String get toastAppointmentCancelled;

  /// No description provided for @toastBookAnotherAction.
  ///
  /// In es, this message translates to:
  /// **'Reservar otra'**
  String get toastBookAnotherAction;

  /// No description provided for @toastReviewSubmitted.
  ///
  /// In es, this message translates to:
  /// **'Gracias. Le haremos llegar tu comentario a {name}.'**
  String toastReviewSubmitted(String name);

  /// No description provided for @toastEnabled.
  ///
  /// In es, this message translates to:
  /// **'Activado.'**
  String get toastEnabled;

  /// No description provided for @toastDisabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivado.'**
  String get toastDisabled;

  /// No description provided for @toastLoggedOut.
  ///
  /// In es, this message translates to:
  /// **'Cerraste sesión.'**
  String get toastLoggedOut;

  /// No description provided for @toastMarkedAllRead.
  ///
  /// In es, this message translates to:
  /// **'Marcaste todo como leído.'**
  String get toastMarkedAllRead;

  /// No description provided for @toastStillOffline.
  ///
  /// In es, this message translates to:
  /// **'Todavía sin conexión. Inténtalo en un momento.'**
  String get toastStillOffline;

  /// No description provided for @dayMonShort.
  ///
  /// In es, this message translates to:
  /// **'Lun'**
  String get dayMonShort;

  /// No description provided for @dayTueShort.
  ///
  /// In es, this message translates to:
  /// **'Mar'**
  String get dayTueShort;

  /// No description provided for @dayWedShort.
  ///
  /// In es, this message translates to:
  /// **'Mié'**
  String get dayWedShort;

  /// No description provided for @dayThuShort.
  ///
  /// In es, this message translates to:
  /// **'Jue'**
  String get dayThuShort;

  /// No description provided for @dayFriShort.
  ///
  /// In es, this message translates to:
  /// **'Vie'**
  String get dayFriShort;

  /// No description provided for @daySatShort.
  ///
  /// In es, this message translates to:
  /// **'Sáb'**
  String get daySatShort;

  /// No description provided for @daySunShort.
  ///
  /// In es, this message translates to:
  /// **'Dom'**
  String get daySunShort;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

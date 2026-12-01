<div align="center">

# Maison Nácar

**Reservas de salón de belleza en Barranco, Lima — servicio, estilista, fecha y listo.**

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13-0175C2?logo=dart&logoColor=white)
![state](https://img.shields.io/badge/state-BLoC-1F9E8B)
![routing](https://img.shields.io/badge/routing-go__router-F4735E)
![DI](https://img.shields.io/badge/DI-get__it-orange)
![persistencia](https://img.shields.io/badge/persistencia-hydrated__bloc-4B8BBE)
![Google Maps](https://img.shields.io/badge/Google%20Maps-SDK-4285F4)
![goldens](https://img.shields.io/badge/goldens-alchemist-FF6F00)
![idioma](https://img.shields.io/badge/idioma-es__PE-yellow)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-lightgrey?logo=apple&logoColor=white)
![Tests](https://img.shields.io/badge/tests-widget%20%2B%20golden-success)
![Version](https://img.shields.io/badge/version-1.0.0-blue)

</div>

---

Aplicación en **Flutter + BLoC** para reservar citas en un salón de belleza: elige servicio, estilista, fecha y hora, y confirma deslizando. Incluye mapa del salón, notificaciones y gestión de citas.

## Capturas

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-onboarding.png" width="200" /><br/><sub>Onboarding</sub></td>
    <td align="center"><img src="docs/screenshots/02-login.png" width="200" /><br/><sub>Inicio de sesión</sub></td>
    <td align="center"><img src="docs/screenshots/03-home.png" width="200" /><br/><sub>Inicio</sub></td>
    <td align="center"><img src="docs/screenshots/04-servicios.png" width="200" /><br/><sub>Servicios</sub></td>
  </tr>
</table>

## Funcionalidades

- **Reserva en cuatro pasos:** servicio, estilista, fecha/hora y confirmación deslizando.
- **Servicios** por categoría (cabello, color, uñas, pestañas y cejas, spa) con búsqueda.
- **Citas:** próxima cita, reprogramar o cancelar.
- **Estilistas** con disponibilidad y calificación.
- **Pago**, notificaciones y perfil.
- Mapa del salón con Google Maps.

## Stack

| Capa | Tecnología |
| --- | --- |
| Estado | `flutter_bloc`, `hydrated_bloc`, `equatable` |
| Navegación | `go_router` |
| Inyección | `get_it` |
| Modelos | `freezed_annotation`, `json_annotation` |
| UI | `material_ui`, `flutter_svg`, `flutter_animate` |
| Mapas y enlaces | `google_maps_flutter`, `url_launcher` |
| Configuración | `flutter_dotenv` |
| Pruebas | `flutter_test`, `bloc_test`, `mocktail`, `alchemist` (golden tests) |

### Estructura

```
lib/
├── app/        # configuración de la app
├── core/       # tema, utilidades y widgets compartidos
├── features/   # auth, catalog, booking, availability, stylist,
│               # appointments, payment, notifications, profile
└── l10n/       # textos
```

## Ejecución y pruebas

```bash
flutter pub get
flutter test
flutter run
```

## Clave de Google Maps

La clave **no está en el repo**.

- **Android:** agrega `MAPS_API_KEY=tu_clave` en `android/local.properties`.
- **iOS:** copia `ios/Flutter/Secrets.xcconfig.example` a `ios/Flutter/Secrets.xcconfig` y pon tu clave.

Habilita **Maps SDK for Android** y **Maps SDK for iOS** en Google Cloud y restringe la clave por paquete / bundle ID.

El usuario de demostración es `michaeldev@gmail.com`; también puedes explorar sin cuenta.

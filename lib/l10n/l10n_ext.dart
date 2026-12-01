import 'package:material_ui/material_ui.dart';
import 'app_localizations.dart';
import 'app_localizations_es.dart';

export 'app_localizations.dart';

extension NacarL10nExt on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) as AppLocalizations? ?? AppLocalizationsEs();
}

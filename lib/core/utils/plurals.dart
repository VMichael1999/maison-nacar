abstract final class Plurals {
  static String services(int count) =>
      count == 1 ? '1 servicio' : '$count servicios';

  static String hours(int count) => count == 1 ? '1 hora' : '$count horas';

  static String extras(int count) => count == 1 ? '1 extra' : '$count extras';

  static String secondsWord(int count) => count == 1 ? 'segundo' : 'segundos';
}

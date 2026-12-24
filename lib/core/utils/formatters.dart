/// Utilitaires de formatage (heures, durées, opérations, nombres).
class Formatters {
  Formatters._();

  static String formatHhMm(int minutes) {
    final d = minutes ~/ 1440;
    final r = ((minutes % 1440) + 1440) % 1440;
    final h = (r ~/ 60).toString().padLeft(2, '0');
    final m = (r % 60).toString().padLeft(2, '0');
    if (d > 0) {
      return d == 1 ? 'Demain $h:$m' : 'J+$d $h:$m';
    }
    return '$h:$m';
  }

  static String formatDuration(int minutes) {
    final m = minutes < 0 ? 0 : minutes;
    if (m < 60) return '$m min';
    final h = m ~/ 60;
    final rem = m % 60;
    if (rem == 0) return '${h}h';
    return '${h}h${rem.toString().padLeft(2, '0')}';
  }

  static String formatOpLabel(String type) {
    switch (type) {
      case 'import':
        return 'Enlèvement import';
      case 'export':
        return 'Livraison export';
      case 'vide_retour':
        return 'Retour de vide';
      case 'vide_enl':
        return 'Enlèvement de vide';
      case 'transit':
        return 'Transit';
      default:
        return type;
    }
  }

  static String formatFrenchNumber(double value) =>
      value.toString().replaceAll('.', ',');
}

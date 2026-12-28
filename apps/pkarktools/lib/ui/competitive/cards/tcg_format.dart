import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../data/tcg/tcg_meta.dart';
import '../../common/format.dart';

/// Porcentaje con un decimal y el formato del idioma: «51,2 %» / «51.2%».
String tcgPercent(BuildContext context, double pct) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.decimalPercentPattern(locale: locale, decimalDigits: 1).format(pct / 100);
}

/// «1.º» / «1st», «2.º» / «2nd»…
String tcgOrdinal(BuildContext context, int n) {
  if (context.isSpanish) return '$n.º';
  final mod100 = n % 100;
  final suffix = (mod100 >= 11 && mod100 <= 13)
      ? 'th'
      : switch (n % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return '$n$suffix';
}

/// Espacios duros: una fecha («23 dic») no se parte en dos líneas.
String tcgNbsp(String s) => s.replaceAll(' ', '\u00a0');

/// «23–27 dic» / «Dec 23–27»; con meses distintos «30 nov–2 dic».
String tcgDateRange(BuildContext context, DateTime from, DateTime to) => tcgNbsp(_dateRange(context, from, to));

String _dateRange(BuildContext context, DateTime from, DateTime to) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final f = DateFormat.MMMd(locale);
  if (from.year == to.year && from.month == to.month && from.day == to.day) return f.format(from);
  if (from.month == to.month && from.year == to.year) {
    // Mismo mes: «23–27 dic» (es) / «Dec 23–27» (en).
    final d = DateFormat.d(locale);
    final full = f.format(to);
    final toDay = d.format(to);
    final fromDay = d.format(from);
    final i = full.lastIndexOf(toDay);
    if (i < 0) return '${f.format(from)}–${f.format(to)}';
    return full.replaceRange(i, i + toDay.length, '$fromDay–$toDay');
  }
  return '${f.format(from)}–${f.format(to)}';
}

/// «9-0-1» (ganadas-perdidas-empates).
String tcgRecordShort(int wins, int losses, int ties) => '$wins-$losses-$ties';

/// Fecha corta de un torneo («27 dic»): en la zona horaria del dispositivo.
String tcgShortDate(BuildContext context, DateTime d) =>
    tcgNbsp(DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).format(d.toLocal()));

/// Nombre de una sección en el idioma de la app.
extension TcgSectionLabel on TcgSection {
  String label(BuildContext context) => switch (this) {
    TcgSection.pokemon => context.l10n.tcgSectionPokemon,
    TcgSection.trainer => context.l10n.tcgSectionTrainer,
    TcgSection.energy => context.l10n.tcgSectionEnergy,
  };
}

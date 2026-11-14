import 'package:flutter/material.dart';

import 'club_orbit_palette.dart';

/// The text font and colours of the map's search bar (playerui's SearchBox), for every search
/// field in both apps: a bold Poppins 14 hint - "Search" in the text colour, what's searched for
/// in the brand blue (as the map's "My interests") - the typed text in the text colour, and the
/// search icon in the accent.
///
/// Only text and icon styling: each field keeps its own border, fill and shape.
class ClubOrbitSearchStyle {
  ClubOrbitSearchStyle._();

  /// The brand blue of the map bar's second line (playerui's primaryColor), on every theme.
  static const Color subjectColor = Color.fromRGBO(0, 149, 246, 1);

  static TextStyle _hint(Color color) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: color,
  );

  /// The hint's "Search" part (or a hint with no subject).
  static TextStyle hintStyle(BuildContext context) =>
      _hint(ClubOrbitPalette.of(context).text);

  /// The hint's subject (e.g. "users").
  static TextStyle hintAccentStyle(BuildContext context) => _hint(subjectColor);

  /// What the user types.
  static TextStyle inputStyle(BuildContext context) =>
      TextStyle(color: ClubOrbitPalette.of(context).text);

  static Color iconColor(BuildContext context) =>
      ClubOrbitPalette.of(context).accent;

  static Icon icon(BuildContext context, {double? size}) =>
      Icon(Icons.search, color: iconColor(context), size: size);

  /// "Search [subject]" as the map shows it, for [InputDecoration.hint]. Without a subject,
  /// [text] is shown as it is in the hint colour (e.g. "Look up an address or place").
  static Widget hint(
    BuildContext context, {
    String? subject,
    String text = 'Search',
  }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: subject == null ? text : '$text ',
            style: hintStyle(context),
          ),
          if (subject != null)
            TextSpan(text: subject, style: hintAccentStyle(context)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

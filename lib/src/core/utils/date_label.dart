import 'package:flutter/material.dart';

String formatEntryDate(BuildContext context, DateTime date) {
  final localizations = MaterialLocalizations.of(context);
  return localizations.formatMediumDate(date);
}

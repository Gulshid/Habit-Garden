import 'dart:convert';

import '../models/habit.dart';

/// Thrown when a backup is malformed, from another app, or too new.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Converts the habit list to and from a human-readable JSON backup.
/// The envelope carries a format id and version so future changes stay safe.
class BackupCodec {
  BackupCodec._();

  static const format = 'habit_garden.backup';
  static const currentVersion = 1;

  static String encode(List<Habit> habits, {DateTime? exportedAt}) {
    final envelope = {
      'format': format,
      'version': currentVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'habits': habits.map((h) => h.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  static List<Habit> decode(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) {
      throw const BackupException('The backup is empty.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      throw const BackupException('That text is not a valid backup.');
    }

    if (decoded is! Map<String, dynamic> || decoded['format'] != format) {
      throw const BackupException('That backup is not from Habit Garden.');
    }

    final version = decoded['version'];
    if (version is! int) {
      throw const BackupException('The backup is missing its version.');
    }
    if (version > currentVersion) {
      throw const BackupException(
        'This backup was made by a newer version of Habit Garden.',
      );
    }

    final rawHabits = decoded['habits'];
    if (rawHabits is! List) {
      throw const BackupException('The backup has no habit list.');
    }

    final List<Habit> habits;
    try {
      habits = rawHabits
          .map((e) => Habit.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Object {
      throw const BackupException('Some habits in the backup are damaged.');
    }

    final ids = habits.map((h) => h.id).toSet();
    if (ids.length != habits.length) {
      throw const BackupException('The backup contains duplicate habits.');
    }

    return habits;
  }
}

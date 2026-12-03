import 'package:flutter_test/flutter_test.dart';
import 'package:habit_garden/models/habit.dart';
import 'package:habit_garden/services/backup_codec.dart';

void main() {
  final created = DateTime(2026, 11, 1);

  Habit sample(String id, {Set<String> days = const {}}) => Habit(
        id: id,
        name: 'Habit $id',
        colorValue: 0xFF2E7D32,
        createdAt: created,
        completedDays: days,
      );

  test('round trip preserves habits and completions', () {
    final original = [
      sample('a', days: {dayKey(DateTime(2026, 11, 2)), dayKey(DateTime(2026, 11, 3))}),
      sample('b'),
    ];
    final restored = BackupCodec.decode(BackupCodec.encode(original));

    expect(restored.length, 2);
    expect(restored.first.id, 'a');
    expect(restored.first.completedDays, original.first.completedDays);
    expect(restored.last.name, 'Habit b');
  });

  test('rejects text that is not JSON', () {
    expect(
      () => BackupCodec.decode('hello world'),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects JSON from another app', () {
    expect(
      () => BackupCodec.decode('{"format":"something.else","version":1,"habits":[]}'),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects backups from a newer version', () {
    final future = '{"format":"${BackupCodec.format}","version":999,"habits":[]}';
    expect(
      () => BackupCodec.decode(future),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects damaged habit entries', () {
    final damaged =
        '{"format":"${BackupCodec.format}","version":1,"habits":[{"id":"x"}]}';
    expect(
      () => BackupCodec.decode(damaged),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects duplicate habit ids', () {
    final encoded = BackupCodec.encode([sample('dup'), sample('dup')]);
    expect(
      () => BackupCodec.decode(encoded),
      throwsA(isA<BackupException>()),
    );
  });
}

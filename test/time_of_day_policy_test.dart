import 'package:ca_app/domain/time_of_day_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const day = TimeOfDay(hour: 7, minute: 0);
  const night = TimeOfDay(hour: 18, minute: 0);

  test('07:00 起算白天', () {
    expect(isNight(DateTime(2026, 9, 15, 7, 0), day, night), isFalse);
  });

  test('18:00 起算夜晚', () {
    expect(isNight(DateTime(2026, 9, 15, 18, 0), day, night), isTrue);
  });

  test('午夜仍是夜晚', () {
    expect(isNight(DateTime(2026, 9, 15, 0, 30), day, night), isTrue);
  });

  test('中午是白天', () {
    expect(isNight(DateTime(2026, 9, 15, 12, 0), day, night), isFalse);
  });

  test('跨午夜：夜晚 22:00 到白天 08:00', () {
    const lateNight = TimeOfDay(hour: 22, minute: 0);
    const morning = TimeOfDay(hour: 8, minute: 0);
    expect(isNight(DateTime(2026, 9, 15, 23, 0), morning, lateNight), isTrue);
    expect(isNight(DateTime(2026, 9, 15, 7, 0), morning, lateNight), isTrue);
    expect(isNight(DateTime(2026, 9, 15, 9, 0), morning, lateNight), isFalse);
  });

  test('两时刻相同抛错', () {
    expect(
      () => isNight(DateTime(2026, 9, 15, 10, 0), day, day),
      throwsArgumentError,
    );
  });
}

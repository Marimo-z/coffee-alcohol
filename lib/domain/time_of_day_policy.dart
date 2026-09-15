import 'package:flutter/material.dart';

/// 按白天/夜晚开始时刻判定当前是否夜晚；两时刻相等视为非法。
bool isNight(DateTime now, TimeOfDay dayStart, TimeOfDay nightStart) {
  final dayM = dayStart.hour * 60 + dayStart.minute;
  final nightM = nightStart.hour * 60 + nightStart.minute;
  if (dayM == nightM) {
    throw ArgumentError('白天与夜晚开始时刻不能相同');
  }
  final nowM = now.hour * 60 + now.minute;
  if (nightM < dayM) {
    return nowM >= nightM && nowM < dayM;
  }
  return nowM >= nightM || nowM < dayM;
}

TimeOfDay minutesToTime(int minutes) {
  final wrapped = minutes % (24 * 60);
  return TimeOfDay(hour: wrapped ~/ 60, minute: wrapped % 60);
}

int timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

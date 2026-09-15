/// 可注入时钟，便于测时段。
class AppClock {
  const AppClock();

  DateTime now() => DateTime.now();
}

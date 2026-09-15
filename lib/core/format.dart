import '../core/constants.dart';
import '../domain/models/enums.dart';

String formatAmount(double? ml, String? label, VolumeUnit unit) {
  if (label != null && label.isNotEmpty) return label;
  if (ml == null) return '';
  if (unit == VolumeUnit.oz) {
    return '${(ml / CaConstants.mlPerOz).toStringAsFixed(1)} oz';
  }
  final isInt = ml == ml.roundToDouble();
  return '${isInt ? ml.toInt() : ml} ml';
}

String formatAbv(double? abv) {
  if (abv == null) return '无酒精';
  final isInt = abv == abv.roundToDouble();
  return '${isInt ? abv.toInt() : abv}% vol';
}

({String title, String subtitle}) greeting({required bool isNight, required DrinkDomain domain}) {
  if (!isNight && domain == DrinkDomain.coffee) {
    return (title: '早安，来杯手冲。', subtitle: '今日咖');
  }
  if (isNight && domain == DrinkDomain.alcohol) {
    return (title: '夜深了，调一杯。', subtitle: '今夜酒');
  }
  if (!isNight && domain == DrinkDomain.alcohol) {
    return (title: '白日饮酒，也从容。', subtitle: '白日酒');
  }
  return (title: '深夜还想喝咖啡。', subtitle: '咖啡');
}

String twoDigits(int value) => value.toString().padLeft(2, '0');

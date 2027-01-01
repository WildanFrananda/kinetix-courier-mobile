import 'package:flutter/material.dart';

abstract final class KinetixShapes {
  static const BorderRadius extraSmallRadius = BorderRadius.all(
    Radius.circular(4),
  );
  static const BorderRadius smallRadius = BorderRadius.all(Radius.circular(6));
  static const BorderRadius mediumRadius = BorderRadius.all(Radius.circular(8));
  static const BorderRadius largeRadius = BorderRadius.all(Radius.circular(10));
  static const BorderRadius extraLargeRadius = BorderRadius.all(
    Radius.circular(12),
  );

  static const RoundedRectangleBorder extraSmall = RoundedRectangleBorder(
    borderRadius: extraSmallRadius,
  );
  static const RoundedRectangleBorder small = RoundedRectangleBorder(
    borderRadius: smallRadius,
  );
  static const RoundedRectangleBorder medium = RoundedRectangleBorder(
    borderRadius: mediumRadius,
  );
  static const RoundedRectangleBorder large = RoundedRectangleBorder(
    borderRadius: largeRadius,
  );
  static const RoundedRectangleBorder extraLarge = RoundedRectangleBorder(
    borderRadius: extraLargeRadius,
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

extension CupertinoTextStyles on BuildContext {
  TextTheme get textTheme => TextTheme.of(this);

  TextStyle? get displaySmall => textTheme.displaySmall;

  TextStyle? get labelLarge => textTheme.labelLarge;

  TextStyle? get displayMedium => textTheme.displayMedium;

  TextStyle? get bodyMedium => textTheme.bodyMedium;
}

extension SizedBoxExtension on num {
  SizedBox get width => SizedBox(width: toDouble());

  SizedBox get height => SizedBox(height: toDouble());
}

extension PaddingExtension on num {
  EdgeInsets get paddingAll => EdgeInsets.all(toDouble());

  EdgeInsets get paddingHorizontal =>
      EdgeInsets.symmetric(horizontal: toDouble());

  EdgeInsets get paddingVertical => EdgeInsets.symmetric(vertical: toDouble());

  EdgeInsets get paddingLeft => EdgeInsets.only(left: toDouble());

  EdgeInsets get paddingRight => EdgeInsets.only(right: toDouble());

  EdgeInsets get paddingTop => EdgeInsets.only(top: toDouble());

  EdgeInsets get paddingBottom => EdgeInsets.only(bottom: toDouble());

  EdgeInsets get paddingSymmetric =>
      EdgeInsets.symmetric(horizontal: toDouble(), vertical: toDouble());
}

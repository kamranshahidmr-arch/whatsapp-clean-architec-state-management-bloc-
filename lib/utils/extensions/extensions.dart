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

extension PaddingExentsionOnWidget on Widget {
  Padding allPadding(num value) =>
      Padding(padding: EdgeInsets.all(value.toDouble()), child: this);

  Padding symmetricPadding({num horizontal = 0, num vertical = 0}) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: horizontal.toDouble(),
      vertical: vertical.toDouble(),
    ),
    child: this,
  );

  Padding onlyPadding({
    num left = 0,
    num right = 0,
    num top = 0,
    num bottom = 0,
  }) => Padding(
    padding: EdgeInsets.only(
      left: left.toDouble(),
      right: right.toDouble(),
      top: top.toDouble(),
      bottom: bottom.toDouble(),
    ),
    child: this,
  );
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

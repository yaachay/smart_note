import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smart_note/app/app.dart';

class CupertinoBtn extends StatelessWidget {
  const CupertinoBtn({
    super.key,
    this.child,
    this.text,
    this.onPressed,
    this.onLongPress,
    this.color,
    this.foregroundColor,
    this.disabledColor,
    this.pressedColor,
    this.borderRadius,
    this.padding,
    this.pressedOpacity,
  });

  final Widget? child;
  final String? text;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? foregroundColor;
  final Color? disabledColor;
  final Color? pressedColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? pressedOpacity;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      color: color ?? Colors.transparent,
      disabledColor: disabledColor ?? CupertinoColors.quaternarySystemFill,
      pressedOpacity: pressedOpacity ?? 0.5,
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      padding: padding ?? EdgeInsets.zero,
      child:
          child ??
          Text(
            text ?? '',
            style: AppStyles.bodyMedium.copyWith(
              color: foregroundColor ?? AppColors.onPrimary,
            ),
          ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:smart_note/app/app.dart';

import 'cupertino_btn.dart';

class LoadingBtn extends HookWidget {
  const LoadingBtn({
    super.key,
    this.child,
    this.text,
    this.tooltip,
    this.onPressed,
    this.onLongPress,
    this.loadingIndicator,
    this.loadingColor,
    this.loadingIndicatorRadius = 10,
    this.color,
    this.foregroundColor,
    this.disabledColor,
    this.borderRadius,
    this.padding,
    this.pressedOpacity,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  final Widget? child;
  final String? text;
  final String? tooltip;
  final FutureOr<void> Function()? onPressed;
  final FutureOr<void> Function()? onLongPress;
  final Widget? loadingIndicator;
  final Color? loadingColor;
  final double loadingIndicatorRadius;
  final Color? color;
  final Color? foregroundColor;
  final Color? disabledColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? pressedOpacity;
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    final textColor = foregroundColor ?? AppColors.onPrimary;
    final buttonChild = child ?? Text(text ?? '');
    final isLoading = useState<bool>(false);

    return CupertinoBtn(
      onPressed: isLoading.value
          ? null
          : () async {
              isLoading.value = true;
              try {
                await onPressed?.call();
              } finally {
                isLoading.value = false;
              }
            },
      onLongPress: isLoading.value
          ? null
          : () async {
              isLoading.value = true;
              try {
                await onLongPress?.call();
              } finally {
                isLoading.value = false;
              }
            },
      color: color,
      foregroundColor: foregroundColor,
      disabledColor: disabledColor,
      borderRadius: borderRadius,
      padding: padding,
      pressedOpacity: pressedOpacity,
      child: Tooltip(
        message: tooltip,
        child: DefaultTextStyle(
          style: AppStyles.bodyMedium.copyWith(color: textColor),
          child: AnimatedSwitcher(
            duration: animationDuration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: isLoading.value
                ? KeyedSubtree(
                    key: const ValueKey('loading'),
                    child: Transform.scale(
                      scale: 0.7,
                      child:
                          loadingIndicator ??
                          CircularProgressIndicator(
                            color: loadingColor ?? AppColors.primary,
                          ),
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey('content'),
                    child: buttonChild,
                  ),
          ),
        ),
      ),
    );
  }
}

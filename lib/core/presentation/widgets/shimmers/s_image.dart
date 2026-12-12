import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_note/app/app.dart';

class SImage extends StatelessWidget {
  const SImage({
    this.width = 100,
    this.height = 100,
    super.key,
    this.margin,
    this.padding,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.placeholder,
  });

  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: AppColors.shimmerBaseColor,
          highlightColor: AppColors.shimmerHighlightColor,
          child: Container(
            width: width,
            height: height,
            margin: margin,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              shape: shape,
              color: AppColors.cardColor,
            ),
          ),
        ),
        placeholder ??
            Icon(
              Icons.photo,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ],
    );
  }
}

import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class SText extends StatelessWidget {
  const SText({
    this.maxLines = 1,
    super.key,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.lineHeight = 14,
    this.lineWidth,
    this.separatorBuilder,
  });
  const SText.title({
    this.maxLines = 1,
    super.key,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.lineHeight = 20,
    this.lineWidth,
    this.separatorBuilder,
  });

  final int maxLines;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double? lineHeight;
  final double? lineWidth;
  final Widget Function()? separatorBuilder;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBaseColor,
      highlightColor: AppColors.shimmerHighlightColor,
      child: SeparatedColumn(
        separatorBuilder: separatorBuilder ?? () => 3.vGap,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: List.generate(
          maxLines,
          (i) => Container(
            width: i + 1 == maxLines
                ? lineWidth ?? double.infinity
                : double.infinity,
            height: lineHeight,
            color: AppColors.cardBgColor,
          ),
        ).toList(),
      ),
    );
  }
}

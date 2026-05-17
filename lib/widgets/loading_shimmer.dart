import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        _LoadingBox(height: 260),
        SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _LoadingBox(height: 88)),
            SizedBox(width: 12),
            Expanded(child: _LoadingBox(height: 88)),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _LoadingBox(height: 88)),
            SizedBox(width: 12),
            Expanded(child: _LoadingBox(height: 88)),
          ],
        ),
        SizedBox(height: 18),
        _LoadingBox(height: 150),
      ],
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.45, end: 0.9),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, opacity, _) {
        return Opacity(
          opacity: opacity,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.border),
            ),
          ),
        );
      },
      onEnd: () {},
    );
  }
}

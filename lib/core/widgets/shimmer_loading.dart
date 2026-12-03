import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 80,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Shimmer.fromColors(
      baseColor: p.card,
      highlightColor: p.border,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Esqueleto da lista de ativos (mesma geometria das linhas reais).
class AssetCardShimmer extends StatelessWidget {
  const AssetCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    // Column (não ListView): vive dentro de SliverFillRemaining(hasScrollBody:false).
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          const ShimmerBox(height: 120, radius: 20),
          const SizedBox(height: 28),
          for (int i = 0; i < 5; i++) ...[
            const Row(
              children: [
                ShimmerBox(width: 42, height: 42, radius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 90, height: 14, radius: 6),
                      SizedBox(height: 8),
                      ShimmerBox(width: 140, height: 12, radius: 6),
                    ],
                  ),
                ),
                ShimmerBox(width: 70, height: 30, radius: 8),
              ],
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}

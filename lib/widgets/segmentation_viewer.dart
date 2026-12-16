import 'dart:io';
import 'package:flutter/material.dart';
import '../models/health_check_models.dart';

/// Image viewer supporting Original, Enhanced (LAB CLAHE), and Segmented Diagnosis
/// with translucent green leaf polygon shading and color-coded region highlights.
class SegmentationViewer extends StatelessWidget {
  final HealthViewerMode mode;
  final File? imageFile;
  final String? sampleAssetPath;
  final List<LeafSegmentationMask> masks;

  const SegmentationViewer({
    super.key,
    required this.mode,
    required this.imageFile,
    required this.sampleAssetPath,
    required this.masks,
  });

  // High-contrast CLAHE simulation color matrix for visual inspection
  static const ColorFilter _claheEnhancementFilter = ColorFilter.matrix(<double>[
    1.22, 0.0, 0.0, 0.0, -18.0,
    0.0, 1.28, 0.0, 0.0, -16.0,
    0.0, 0.0, 1.22, 0.0, -18.0,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget imageLayer;
    if (imageFile != null) {
      imageLayer = Image.file(imageFile!, fit: BoxFit.cover);
    } else if (sampleAssetPath != null) {
      imageLayer = Image.asset(
        sampleAssetPath!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallbackGraphic(theme),
      );
    } else {
      imageLayer = _buildFallbackGraphic(theme);
    }

    if (mode == HealthViewerMode.enhancedClahe ||
        mode == HealthViewerMode.segmentedDiagnosis) {
      imageLayer = ColorFiltered(
        colorFilter: _claheEnhancementFilter,
        child: imageLayer,
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 11,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: theme.colorScheme.surface,
              child: imageLayer,
            ),
            if (mode == HealthViewerMode.segmentedDiagnosis)
              CustomPaint(
                painter: _SegmentationPolygonPainter(masks: masks),
              ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  mode == HealthViewerMode.original
                      ? 'Normal Photo'
                      : mode == HealthViewerMode.enhancedClahe
                          ? 'Clear Contrast View'
                          : 'Leaf Area Highlights',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackGraphic(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.15),
            theme.colorScheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.eco_rounded,
          size: 84,
          color: theme.colorScheme.primary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _SegmentationPolygonPainter extends CustomPainter {
  final List<LeafSegmentationMask> masks;

  _SegmentationPolygonPainter({required this.masks});

  @override
  void paint(Canvas canvas, Size size) {
    for (final mask in masks) {
      if (mask.normalizedPoints.length < 3) continue;

      final path = Path();
      final first = Offset(
        mask.normalizedPoints.first.dx * size.width,
        mask.normalizedPoints.first.dy * size.height,
      );
      path.moveTo(first.dx, first.dy);

      for (int i = 1; i < mask.normalizedPoints.length; i++) {
        final pt = mask.normalizedPoints[i];
        path.lineTo(pt.dx * size.width, pt.dy * size.height);
      }
      path.close();

      final fillPaint = Paint()
        ..color = mask.color.withValues(alpha: mask.isBaselineLeaf ? 0.22 : 0.42)
        ..style = PaintingStyle.fill;

      final strokePaint = Paint()
        ..color = mask.color.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = mask.isBaselineLeaf ? 2.0 : 2.6;

      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentationPolygonPainter oldDelegate) {
    return oldDelegate.masks != masks;
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/almanac_models.dart';

enum Viewer3DMode { fullSystem, componentCloseup }

/// Interactive 3D Hydroponic NFT System & IoT Component Simulator.
/// Supports touch drag 3D orbit (yaw/pitch), glowing pathing to selected IoT parts,
/// and isolated 3D close-up inspection of each hardware component.
class Hydroponic3DViewer extends StatefulWidget {
  final IotComponentNode selectedComponent;
  final Viewer3DMode mode;

  const Hydroponic3DViewer({
    super.key,
    required this.selectedComponent,
    required this.mode,
  });

  @override
  State<Hydroponic3DViewer> createState() => _Hydroponic3DViewerState();
}

class _Hydroponic3DViewerState extends State<Hydroponic3DViewer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _yaw = -0.52;
  double _pitch = 0.34;
  double _zoom = 1.0;
  bool _autoRotate = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetAngle() {
    setState(() {
      _yaw = -0.52;
      _pitch = 0.34;
      _zoom = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF07110B) : const Color(0xFF0E2318),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.55), width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 290,
            width: double.infinity,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _autoRotate = false;
                  _yaw += details.delta.dx * 0.01;
                  _pitch = (_pitch + details.delta.dy * 0.008).clamp(-0.75, 0.95);
                });
              },
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final double effectiveYaw =
                      _autoRotate ? _yaw + (_controller.value * math.pi * 2) : _yaw;
                  return CustomPaint(
                    painter: _Hydro3DPainter(
                      yaw: effectiveYaw,
                      pitch: _pitch,
                      zoom: _zoom,
                      animPhase: _controller.value,
                      selectedComponent: widget.selectedComponent,
                      mode: widget.mode,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 10,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: widget.selectedComponent.color.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.view_in_ar_rounded,
                                    size: 14, color: widget.selectedComponent.color),
                                const SizedBox(width: 5),
                                Text(
                                  widget.mode == Viewer3DMode.fullSystem
                                      ? '3D NFT Hydroponic Rack'
                                      : '3D View: ${widget.selectedComponent.shortLabel}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Row(
                            children: [
                              _buildOverlayButton(
                                icon: _autoRotate
                                    ? Icons.pause_circle_outline_rounded
                                    : Icons.play_circle_outline_rounded,
                                tooltip: _autoRotate ? 'Pause Spin' : 'Auto Spin',
                                onTap: () => setState(() => _autoRotate = !_autoRotate),
                              ),
                              const SizedBox(width: 4),
                              _buildOverlayButton(
                                icon: Icons.zoom_in_rounded,
                                tooltip: 'Zoom In',
                                onTap: () => setState(() => _zoom = (_zoom + 0.15).clamp(0.75, 1.45)),
                              ),
                              const SizedBox(width: 4),
                              _buildOverlayButton(
                                icon: Icons.restart_alt_rounded,
                                tooltip: 'Reset View',
                                onTap: _resetAngle,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Drag to rotate 360°',
                              style: TextStyle(color: Colors.white70, fontSize: 10.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: Colors.white),
        ),
      ),
    );
  }
}

class _Vec3 {
  final double x;
  final double y;
  final double z;
  const _Vec3(this.x, this.y, this.z);
}

class _ProjectedQuad {
  final List<Offset> points;
  final double depth;
  final Color fillColor;
  final Color strokeColor;

  const _ProjectedQuad({
    required this.points,
    required this.depth,
    required this.fillColor,
    required this.strokeColor,
  });
}

class _Hydro3DPainter extends CustomPainter {
  final double yaw;
  final double pitch;
  final double zoom;
  final double animPhase;
  final IotComponentNode selectedComponent;
  final Viewer3DMode mode;

  _Hydro3DPainter({
    required this.yaw,
    required this.pitch,
    required this.zoom,
    required this.animPhase,
    required this.selectedComponent,
    required this.mode,
  });

  ({Offset screen, double depth}) _project(_Vec3 p, Size size) {
    // Rotate around Y (yaw)
    final double cosY = math.cos(yaw);
    final double sinY = math.sin(yaw);
    final double x1 = p.x * cosY - p.z * sinY;
    final double z1 = p.x * sinY + p.z * cosY;

    // Rotate around X (pitch)
    final double cosP = math.cos(pitch);
    final double sinP = math.sin(pitch);
    final double y2 = p.y * cosP - z1 * sinP;
    final double z2 = p.y * sinP + z1 * cosP;

    const double cameraDist = 3.8;
    final double scale = (math.min(size.width, size.height) * 0.44 * zoom) *
        (cameraDist / (cameraDist + z2));

    return (
      screen: Offset(size.width / 2 + x1 * scale, size.height / 2 + y2 * scale),
      depth: z2,
    );
  }

  void _addBox(
    List<_ProjectedQuad> quads,
    Size size, {
    required double cx,
    required double cy,
    required double cz,
    required double w,
    required double h,
    required double d,
    required Color color,
    Color? strokeColor,
    double alpha = 0.94,
  }) {
    final hw = w / 2;
    final hh = h / 2;
    final hd = d / 2;

    final verts = [
      _Vec3(cx - hw, cy - hh, cz - hd),
      _Vec3(cx + hw, cy - hh, cz - hd),
      _Vec3(cx + hw, cy + hh, cz - hd),
      _Vec3(cx - hw, cy + hh, cz - hd),
      _Vec3(cx - hw, cy - hh, cz + hd),
      _Vec3(cx + hw, cy - hh, cz + hd),
      _Vec3(cx + hw, cy + hh, cz + hd),
      _Vec3(cx - hw, cy + hh, cz + hd),
    ];

    final projected = verts.map((v) => _project(v, size)).toList();
    const faces = [
      [0, 1, 2, 3], // back
      [4, 5, 6, 7], // front
      [0, 1, 5, 4], // top
      [3, 2, 6, 7], // bottom
      [0, 3, 7, 4], // left
      [1, 2, 6, 5], // right
    ];
    const shadeFactors = [0.78, 0.96, 1.0, 0.65, 0.84, 0.90];

    for (int f = 0; f < faces.length; f++) {
      final indices = faces[f];
      final avgDepth = indices.fold<double>(0, (s, idx) => s + projected[idx].depth) / 4.0;
      final base = color;
      final factor = shadeFactors[f];
      final shaded = Color.fromARGB(
        (alpha * 255).round().clamp(0, 255),
        ((base.r * 255) * factor).round().clamp(0, 255),
        ((base.g * 255) * factor).round().clamp(0, 255),
        ((base.b * 255) * factor).round().clamp(0, 255),
      );
      quads.add(_ProjectedQuad(
        points: indices.map((idx) => projected[idx].screen).toList(),
        depth: avgDepth,
        fillColor: shaded,
        strokeColor: strokeColor ?? Colors.white.withValues(alpha: 0.16),
      ));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle 3D Grid Floor
    final floorGrid = Paint()
      ..color = const Color(0xFF22C55E).withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    for (double g = -1.2; g <= 1.21; g += 0.4) {
      final pA = _project(_Vec3(g, 0.96, -1.0), size).screen;
      final pB = _project(_Vec3(g, 0.96, 1.0), size).screen;
      canvas.drawLine(pA, pB, floorGrid);

      final pC = _project(_Vec3(-1.2, 0.96, g * 0.83), size).screen;
      final pD = _project(_Vec3(1.2, 0.96, g * 0.83), size).screen;
      canvas.drawLine(pC, pD, floorGrid);
    }

    if (mode == Viewer3DMode.componentCloseup) {
      _paintComponentCloseup(canvas, size);
      return;
    }

    _paintFullHydroponicSystem(canvas, size);
  }

  void _paintFullHydroponicSystem(Canvas canvas, Size size) {
    final List<_ProjectedQuad> quads = [];

    // 1. Structural Rack Uprights (4 corner aluminum posts)
    const rackPosts = [
      [-0.68, -0.35],
      [0.68, -0.35],
      [-0.68, 0.35],
      [0.68, 0.35],
    ];
    for (final post in rackPosts) {
      _addBox(
        quads,
        size,
        cx: post[0],
        cy: 0.05,
        cz: post[1],
        w: 0.06,
        h: 1.80,
        d: 0.06,
        color: const Color(0xFF64748B),
      );
    }

    // 2. Reservoir Tank Shell & Nutrient Water Fill
    _addBox(
      quads,
      size,
      cx: 0.0,
      cy: 0.72,
      cz: 0.0,
      w: 1.18,
      h: 0.46,
      d: 0.72,
      color: const Color(0xFF1E293B),
      strokeColor: Colors.white.withValues(alpha: 0.25),
      alpha: 0.78,
    );
    _addBox(
      quads,
      size,
      cx: 0.0,
      cy: 0.77,
      cz: 0.0,
      w: 1.10,
      h: 0.30,
      d: 0.64,
      color: const Color(0xFF0EA5E9),
      strokeColor: const Color(0xFF38BDF8),
      alpha: 0.45,
    );

    // 3. Two NFT Grow Channels with Net Cups & Planted Greens
    for (final zPos in [-0.18, 0.18]) {
      _addBox(
        quads,
        size,
        cx: 0.0,
        cy: -0.15,
        cz: zPos,
        w: 1.38,
        h: 0.14,
        d: 0.22,
        color: const Color(0xFFE2E8F0),
        strokeColor: Colors.black26,
      );

      // 4 Leafy Green Plant Clusters per Channel
      for (final xPos in [-0.46, -0.16, 0.15, 0.45]) {
        _addBox(
          quads,
          size,
          cx: xPos,
          cy: -0.24,
          cz: zPos,
          w: 0.11,
          h: 0.06,
          d: 0.11,
          color: const Color(0xFF1E293B),
        );
        _addBox(
          quads,
          size,
          cx: xPos,
          cy: -0.34,
          cz: zPos,
          w: 0.20,
          h: 0.15,
          d: 0.19,
          color: const Color(0xFF22C55E),
          strokeColor: const Color(0xFF86EFAC),
        );
      }
    }

    // 4. Overhead LED Grow-Light Canopy Bar
    _addBox(
      quads,
      size,
      cx: 0.0,
      cy: -0.80,
      cz: 0.0,
      w: 1.34,
      h: 0.08,
      d: 0.44,
      color: selectedComponent.id == 'led_bar'
          ? const Color(0xFFFDE047)
          : const Color(0xFFCBD5E1),
    );

    // 5. Render All IoT Hardware Nodes on Rack
    for (final node in AlmanacCatalog.iotComponents) {
      final bool isSel = node.id == selectedComponent.id;
      final double boxSize = isSel ? 0.16 : 0.12;
      _addBox(
        quads,
        size,
        cx: node.pos3d[0],
        cy: node.pos3d[1],
        cz: node.pos3d[2],
        w: node.shape == IotComponentShape.dosingPumpBank ? 0.22 : boxSize,
        h: boxSize,
        d: boxSize,
        color: isSel ? node.color : node.color.withValues(alpha: 0.8),
        strokeColor: isSel ? Colors.white : Colors.white24,
      );
    }

    // Sort quads back-to-front by Z depth
    quads.sort((a, b) => b.depth.compareTo(a.depth));

    for (final q in quads) {
      final path = Path()..addPolygon(q.points, true);
      canvas.drawPath(path, Paint()..color = q.fillColor);
      canvas.drawPath(
        path,
        Paint()
          ..color = q.strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // 6. Soft LED Light Cone Glow
    final ledCenter = _project(const _Vec3(0, -0.75, 0), size).screen;
    final canopyLeft = _project(const _Vec3(-0.62, -0.35, 0), size).screen;
    final canopyRight = _project(const _Vec3(0.62, -0.35, 0), size).screen;
    final lightCone = Path()
      ..moveTo(ledCenter.dx - 24, ledCenter.dy)
      ..lineTo(ledCenter.dx + 24, ledCenter.dy)
      ..lineTo(canopyRight.dx, canopyRight.dy)
      ..lineTo(canopyLeft.dx, canopyLeft.dy)
      ..close();
    canvas.drawPath(
      lightCone,
      Paint()
        ..color = const Color(0xFFFDE047).withValues(alpha: 0.08),
    );

    // 7. Water Supply & Return Pipes
    _draw3DPipe(
      canvas,
      size,
      [
        const _Vec3(0.46, 0.78, -0.10),
        const _Vec3(0.68, 0.78, -0.10),
        const _Vec3(0.68, -0.15, -0.18),
        const _Vec3(0.58, -0.15, -0.18),
      ],
      const Color(0xFF38BDF8).withValues(alpha: 0.65),
      3.5,
    );
    _draw3DPipe(
      canvas,
      size,
      [
        const _Vec3(-0.64, -0.12, 0.18),
        const _Vec3(-0.64, 0.56, 0.18),
        const _Vec3(-0.42, 0.56, 0.18),
      ],
      const Color(0xFF0EA5E9).withValues(alpha: 0.6),
      3.0,
    );

    // 8. Animated Glowing Path to Selected IoT Component
    final pathPts = selectedComponent.pathFromHub3d
        .map((coords) => _project(_Vec3(coords[0], coords[1], coords[2]), size).screen)
        .toList();

    if (pathPts.length >= 2) {
      final path = Path()..moveTo(pathPts.first.dx, pathPts.first.dy);
      for (int i = 1; i < pathPts.length; i++) {
        path.lineTo(pathPts[i].dx, pathPts[i].dy);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = selectedComponent.color.withValues(alpha: 0.35)
          ..strokeWidth = 7.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = selectedComponent.color
          ..strokeWidth = 2.8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Animated signal pulse dot along path
      final metrics = path.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final t = (animPhase * 2.5) % 1.0;
        final tangent = metric.getTangentForOffset(metric.length * t);
        if (tangent != null) {
          canvas.drawCircle(
            tangent.position,
            7.0,
            Paint()..color = selectedComponent.color.withValues(alpha: 0.45),
          );
          canvas.drawCircle(
            tangent.position,
            4.0,
            Paint()..color = Colors.white,
          );
        }
      }
    }

    // 9. Pulsing Ring Callout around Selected Component
    final targetScreen = _project(
      _Vec3(selectedComponent.pos3d[0], selectedComponent.pos3d[1], selectedComponent.pos3d[2]),
      size,
    ).screen;
    final pulseRadius = 14.0 + 4.0 * math.sin(animPhase * math.pi * 4);
    canvas.drawCircle(
      targetScreen,
      pulseRadius,
      Paint()
        ..color = selectedComponent.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  void _draw3DPipe(
      Canvas canvas, Size size, List<_Vec3> pts, Color color, double strokeWidth) {
    final screenPts = pts.map((p) => _project(p, size).screen).toList();
    final path = Path()..moveTo(screenPts.first.dx, screenPts.first.dy);
    for (int i = 1; i < screenPts.length; i++) {
      path.lineTo(screenPts[i].dx, screenPts[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Close-up 3D view of the currently selected IoT hardware component.
  void _paintComponentCloseup(Canvas canvas, Size size) {
    final List<_ProjectedQuad> quads = [];
    final color = selectedComponent.color;

    switch (selectedComponent.shape) {
      case IotComponentShape.esp32Controller:
        _addBox(quads, size, cx: 0, cy: 0, cz: 0, w: 0.95, h: 0.14, d: 0.56, color: const Color(0xFF1E293B));
        _addBox(quads, size, cx: 0.25, cy: -0.10, cz: 0, w: 0.34, h: 0.08, d: 0.34, color: const Color(0xFF94A3B8));
        _addBox(quads, size, cx: -0.42, cy: -0.06, cz: 0, w: 0.14, h: 0.10, d: 0.18, color: const Color(0xFFCBD5E1));
        for (double px = -0.35; px <= 0.35; px += 0.14) {
          _addBox(quads, size, cx: px, cy: 0.10, cz: 0.22, w: 0.05, h: 0.10, d: 0.05, color: color);
          _addBox(quads, size, cx: px, cy: 0.10, cz: -0.22, w: 0.05, h: 0.10, d: 0.05, color: color);
        }
        break;
      case IotComponentShape.phProbe:
      case IotComponentShape.ecProbe:
      case IotComponentShape.waterTempProbe:
        _addBox(quads, size, cx: 0, cy: -0.45, cz: 0, w: 0.24, h: 0.28, d: 0.24, color: const Color(0xFF334155));
        _addBox(quads, size, cx: 0, cy: 0.02, cz: 0, w: 0.18, h: 0.72, d: 0.18, color: color);
        _addBox(quads, size, cx: 0, cy: 0.45, cz: 0, w: 0.12, h: 0.22, d: 0.12, color: const Color(0xFFE2E8F0));
        break;
      case IotComponentShape.dosingPumpBank:
        _addBox(quads, size, cx: 0, cy: 0.12, cz: 0, w: 1.30, h: 0.36, d: 0.44, color: const Color(0xFF1E293B));
        for (final x in [-0.45, -0.15, 0.15, 0.45]) {
          _addBox(quads, size, cx: x, cy: -0.16, cz: 0.06, w: 0.22, h: 0.24, d: 0.26, color: color);
        }
        break;
      case IotComponentShape.submersiblePump:
        _addBox(quads, size, cx: 0, cy: 0.10, cz: 0, w: 0.72, h: 0.56, d: 0.58, color: const Color(0xFF0F172A));
        _addBox(quads, size, cx: 0.15, cy: -0.32, cz: 0, w: 0.18, h: 0.34, d: 0.18, color: color);
        _addBox(quads, size, cx: -0.38, cy: 0.10, cz: 0, w: 0.08, h: 0.40, d: 0.40, color: const Color(0xFF38BDF8));
        break;
      case IotComponentShape.ledGrowBar:
        _addBox(quads, size, cx: 0, cy: -0.04, cz: 0, w: 1.42, h: 0.14, d: 0.46, color: const Color(0xFF94A3B8));
        for (double x = -0.52; x <= 0.52; x += 0.26) {
          _addBox(quads, size, cx: x, cy: 0.06, cz: 0, w: 0.16, h: 0.05, d: 0.32, color: color);
        }
        break;
      case IotComponentShape.ultrasonicLevel:
        _addBox(quads, size, cx: 0, cy: 0, cz: 0, w: 0.92, h: 0.42, d: 0.12, color: const Color(0xFF1D4ED8));
        _addBox(quads, size, cx: -0.22, cy: 0, cz: 0.16, w: 0.30, h: 0.30, d: 0.24, color: color);
        _addBox(quads, size, cx: 0.22, cy: 0, cz: 0.16, w: 0.30, h: 0.30, d: 0.24, color: color);
        break;
    }

    quads.sort((a, b) => b.depth.compareTo(a.depth));
    for (final q in quads) {
      final path = Path()..addPolygon(q.points, true);
      canvas.drawPath(path, Paint()..color = q.fillColor);
      canvas.drawPath(
        path,
        Paint()
          ..color = q.strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Hydro3DPainter oldDelegate) => true;
}

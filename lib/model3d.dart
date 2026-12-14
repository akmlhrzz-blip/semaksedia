import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

/// Interactive 3D model: slowly spins while idle, drag to rotate freely.
class Model3D extends StatelessWidget {
  final String id;
  final String name;
  final double height;
  const Model3D(this.id, {super.key, required this.name, this.height = 340});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: ModelViewer(
          key: ValueKey(id),
          // Flutter web serves bundled assets under /assets/assets/...
          src: kIsWeb ? 'assets/assets/models/$id.glb' : 'assets/models/$id.glb',
          alt: '3D model of $name',
          ar: false,
          autoRotate: true,
          autoRotateDelay: 0,
          rotationPerSecond: '14deg',
          cameraControls: true,
          disableZoom: true,
          disablePan: true,
          touchAction: TouchAction.panY,
          interactionPrompt: InteractionPrompt.none,
          cameraOrbit: '30deg 68deg auto',
          shadowIntensity: 0,
          exposure: 1.15,
          environmentImage: 'neutral',
          backgroundColor: Colors.transparent,
        ),
      );
}

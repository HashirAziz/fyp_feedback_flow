import 'package:flutter/material.dart';

class ScanControls extends StatelessWidget {
  final bool isFlashOn;
  final dynamic cameraFacing; // CameraFacing enum from mobile_scanner
  final VoidCallback onFlashToggle;
  final VoidCallback onScanAgain;
  final VoidCallback onSwitchCamera;

  const ScanControls({
    super.key,
    required this.isFlashOn,
    required this.cameraFacing,
    required this.onFlashToggle,
    required this.onScanAgain,
    required this.onSwitchCamera,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Flash Button
        _buildControlButton(
          icon: isFlashOn ? Icons.flash_on : Icons.flash_off,
          label: 'Flash',
          onPressed: onFlashToggle,
          color: isFlashOn ? Colors.amber : Colors.white,
        ),

        // Scan Again Button
        _buildControlButton(
          icon: Icons.camera_alt,
          label: 'Scan Again',
          onPressed: onScanAgain,
          color: Colors.blue,
        ),

        // Switch Camera Button
        _buildControlButton(
          icon:
              cameraFacing == null
                  ? Icons.cameraswitch
                  : (cameraFacing.toString().contains('back')
                      ? Icons.camera_rear
                      : Icons.camera_front),
          label: 'Switch',
          onPressed: onSwitchCamera,
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: (0.3)),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 28),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

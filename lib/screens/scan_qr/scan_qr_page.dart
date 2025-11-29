import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'controller/scan_qr_controller.dart';
import 'widgets/scan_controls.dart';
import 'widgets/status_card.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final QRScannerController scannerController = Get.put(QRScannerController());
  final MobileScannerController cameraController = MobileScannerController(
    autoStart: true,
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode],
  );

  bool isFlashOn = false;
  bool isScanning = true;
  CameraFacing cameraFacing = CameraFacing.back;

  Rect scanWindow = Rect.zero;
  final double scanWindowWidth = 280;
  final double scanWindowHeight = 280;

  // Debug variables
  String debugInfo = 'Initializing...';
  int scanCount = 0;

  @override
  void initState() {
    super.initState();
    _initializeScanWindow();
    debugPrint('QRScannerScreen: initState called');
  }

  void _initializeScanWindow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final size = MediaQuery.of(context).size;
        final centerX = size.width / 2;
        final centerY = (size.height - AppBar().preferredSize.height) / 3;

        setState(() {
          scanWindow = Rect.fromCenter(
            center: Offset(centerX, centerY),
            width: scanWindowWidth,
            height: scanWindowHeight,
          );
          debugInfo =
              'Scan Window: ${scanWindow.center.dx.toStringAsFixed(1)}, ${scanWindow.center.dy.toStringAsFixed(1)} | Size: ${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}';
        });

        debugPrint(
          'QRScannerScreen: Scan window initialized at ($centerX, $centerY)',
        );
        debugPrint(
          'QRScannerScreen: Window size: $scanWindowWidth x $scanWindowHeight',
        );
      }
    });
  }

  @override
  void dispose() {
    cameraController.dispose();
    debugPrint('QRScannerScreen: Disposed with $scanCount scans');
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture barcodes) {
    if (!isScanning) {
      debugPrint('QRScannerScreen: Scanning paused, ignoring barcode');
      return;
    }

    if (barcodes.barcodes.isEmpty) {
      debugPrint('QRScannerScreen: No barcodes detected');
      return;
    }

    final barcode = barcodes.barcodes.first;
    scanCount++;

    debugPrint(
      'QRScannerScreen: Barcode #$scanCount detected: ${barcode.rawValue}',
    );
    debugPrint('QRScannerScreen: Barcode corners: ${barcode.corners}');

    if (barcode.rawValue != null) {
      // Check if barcode is within scan window
      final isInWindow = _isBarcodeInScanWindow(barcode);

      setState(() {
        debugInfo =
            'Scan #$scanCount: ${barcode.rawValue!.substring(0, min(20, barcode.rawValue!.length))}... | In Window: $isInWindow';
      });

      if (barcode.rawValue != null &&
          barcode.rawValue?.contains('id') == true) {
        // Auto-pause scanning after successful detection
        setState(() {
          isScanning = false;
        });

        // Process the QR code
        scannerController.scanQRCode(barcode.rawValue!);
      } else {
        scannerController.showPositionMessage();
      }
    } else {
      debugPrint('QRScannerScreen: Barcode rawValue is null');
      setState(() {
        debugInfo = 'Scan #$scanCount: No QR data found';
      });
    }
  }

  int min(int a, int b) => a < b ? a : b;

  bool _isBarcodeInScanWindow(Barcode barcode) {
    if (barcode.corners.isEmpty) {
      debugPrint('QRScannerScreen: No barcode corners available');
      return false;
    }

    // Get barcode bounding box
    final corners = barcode.corners;

    // Calculate center point of barcode
    double minX = corners[0].dx;
    double maxX = corners[0].dx;
    double minY = corners[0].dy;
    double maxY = corners[0].dy;

    for (final corner in corners) {
      if (corner.dx < minX) minX = corner.dx;
      if (corner.dx > maxX) maxX = corner.dx;
      if (corner.dy < minY) minY = corner.dy;
      if (corner.dy > maxY) maxY = corner.dy;
    }

    final barcodeCenter = Offset((minX + maxX) / 2, (minY + maxY) / 3);

    debugPrint(
      'QRScannerScreen: Barcode center: (${barcodeCenter.dx.toStringAsFixed(1)}, ${barcodeCenter.dy.toStringAsFixed(1)})',
    );
    debugPrint('QRScannerScreen: Scan window: $scanWindow');

    // Check if center point is within scan window with some tolerance
    final isInWindow = scanWindow.contains(barcodeCenter);
    debugPrint('QRScannerScreen: Barcode in window: $isInWindow');

    return isInWindow;
  }

  void _resumeScanning() {
    setState(() {
      isScanning = true;
      debugInfo = 'Resumed scanning | Total scans: $scanCount';
    });
    scannerController.clearScanResult();
    debugPrint('QRScannerScreen: Scanning resumed');
  }

  void _toggleFlash() async {
    try {
      await cameraController.toggleTorch();
      setState(() {
        isFlashOn = !isFlashOn;
        debugInfo = 'Flash ${isFlashOn ? 'ON' : 'OFF'} | Scanning: $isScanning';
      });
      debugPrint('QRScannerScreen: Flash toggled: ${isFlashOn ? 'ON' : 'OFF'}');
    } catch (e) {
      debugPrint('Error toggling flash: $e');
      setState(() {
        debugInfo = 'Flash error: $e';
      });
    }
  }

  void _switchCamera() async {
    try {
      cameraFacing =
          cameraFacing == CameraFacing.back
              ? CameraFacing.front
              : CameraFacing.back;

      await cameraController.switchCamera();
      setState(() {
        debugInfo =
            'Camera: ${cameraFacing == CameraFacing.back ? 'BACK' : 'FRONT'}';
      });
      debugPrint(
        'QRScannerScreen: Camera switched to: ${cameraFacing == CameraFacing.back ? 'BACK' : 'FRONT'}',
      );
    } catch (e) {
      debugPrint('Error switching camera: $e');
      setState(() {
        debugInfo = 'Camera switch error: $e';
      });
    }
  }

  void _toggleScanning() {
    setState(() {
      isScanning = !isScanning;
      debugInfo =
          'Scanning ${isScanning ? 'STARTED' : 'PAUSED'} | Total scans: $scanCount';
    });

    if (isScanning) {
      scannerController.clearScanResult();
    }

    debugPrint(
      'QRScannerScreen: Scanning ${isScanning ? 'started' : 'paused'}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'QR Code Scanner',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(
              isScanning ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
            ),
            onPressed: _toggleScanning,
            tooltip: isScanning ? 'Pause Scanning' : 'Resume Scanning',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ).copyWith(bottom: 0),
            color: Colors.black,
            child: Column(
              children: [
                Text(
                  'Scan Student QR Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Position the QR code within the frame',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          // Scanner View
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Camera Preview
                MobileScanner(
                  controller: cameraController,
                  onDetect: _onBarcodeDetected,
                  fit: BoxFit.cover,
                  scanWindow: scanWindow != Rect.zero ? scanWindow : null,
                ),

                // Semi-transparent overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: (0.4)),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withValues(alpha: (0.4)),
                      ],
                    ),
                  ),
                ),

                // Scan Window Overlay - only show when scanWindow is initialized
                if (scanWindow != Rect.zero)
                  IgnorePointer(
                    child: ScanWindowOverlay(
                      scanWindow: scanWindow,
                      controller: cameraController,
                    ),
                  ),

                // Scanning Status Indicator
                Positioned(
                  top: 20,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isScanning
                                    ? Colors.green.withValues(alpha: (0.2))
                                    : Colors.orange.withValues(alpha: (0.2)),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isScanning ? Colors.green : Colors.orange,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isScanning
                                    ? Icons.qr_code_scanner
                                    : Icons.pause,
                                color:
                                    isScanning ? Colors.green : Colors.orange,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isScanning ? 'SCANNING' : 'PAUSED',
                                style: TextStyle(
                                  color:
                                      isScanning ? Colors.green : Colors.orange,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Control Panel
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Status Display
                Obx(() {
                  if (scannerController.isLoading.value) {
                    return StatusCard(
                      message: 'Processing QR Code...',
                      color: Colors.blue,
                      icon: Icons.hourglass_top,
                    );
                  }
                  if (scannerController.errorMessage.value.isNotEmpty) {
                    return StatusCard(
                      message: scannerController.errorMessage.value,
                      color: Colors.red,
                      icon: Icons.error_outline,
                    );
                  }
                  if (scannerController.scanResult.value != null) {
                    final result = scannerController.scanResult.value!;
                    return StatusCard(
                      message:
                          result.isValid ? 'Valid QR Code' : 'Invalid QR Code',
                      color: result.isValid ? Colors.green : Colors.orange,
                      icon: result.isValid ? Icons.check_circle : Icons.warning,
                    );
                  }
                  return StatusCard(
                    message: 'Ready to scan',
                    color: Colors.grey,
                    icon: Icons.qr_code_2,
                  );
                }),

                const SizedBox(height: 20),

                // Control Buttons
                ScanControls(
                  isFlashOn: isFlashOn,
                  cameraFacing: cameraFacing,
                  onFlashToggle: _toggleFlash,
                  onScanAgain: _resumeScanning,
                  onSwitchCamera: _switchCamera,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:get/get.dart';
import 'dart:async';
import '../controller/scanner_controller.dart';
import '../resources/widgets/colors.dart';

class ScreenScannerPage extends StatefulWidget {
  const ScreenScannerPage({super.key});

  @override
  State<ScreenScannerPage> createState() => _ScreenScannerPageState();
}

class _ScreenScannerPageState extends State<ScreenScannerPage> {
  Barcode? _barcode;
  MobileScannerController cameraController = MobileScannerController();
  final ScannerController _scannerController = Get.put(ScannerController());

  bool _isProcessing = false;
  String _statusMessage = 'Ready to scan';
  bool _scannerActive = true;
  bool _isTorchOn = false;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture barcodes) async {
    if (_isProcessing || !_scannerActive) return;

    final barcode = barcodes.barcodes.firstOrNull;
    if (barcode == null || barcode.displayValue == null) return;

    setState(() {
      _barcode = barcode;
      _isProcessing = true;
      _scannerActive = false;
      _statusMessage = 'Verifying...';
    });

    // Stop scanner temporarily
    await cameraController.stop();
    final scannedValue = barcode.displayValue!;

    // Verify ticket through API
    await _verifyTicket(scannedValue);

    // Resume scanning after delay
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isProcessing = false;
        _scannerActive = true;
        _statusMessage = 'Ready to scan';
        _barcode = null;
      });
      await cameraController.start();
    }
  }

  Future<void> _verifyTicket(String ticketSignature) async {
    try {
      final response = await _scannerController.scannerVerification(
          value: ticketSignature
      ).timeout(const Duration(seconds: 15));

      if (mounted) {
        // Extract status and message from response
        int status = response['status'] ?? 0;
        String message = response['message'] ?? 'Verification completed';

        // status: 1 = success (green), status: 0 = failure (red)
        bool isSuccess = status == 1;

        setState(() {
          _statusMessage = message;
        });

        // Show result dialog with color based on status
        _showResultDialog(
            isSuccess ? 'Ticket Verified' : 'Verification Failed',
            message,
            isSuccess ? Colors.green : Colors.red,
            isSuccess ? Icons.check_circle : Icons.error
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Verification failed';
        });

        // Extract error message
        String errorMessage = 'Failed to verify ticket. Please try again.';

        if (e.toString().contains('Exception:')) {
          errorMessage = e.toString().replaceAll('Exception:', '').trim();
        }

        // Show error dialog
        _showResultDialog(
          'Verification Failed',
          errorMessage,
          Colors.red,
          Icons.error,
        );
      }
    }
  }

  void _showResultDialog(
      String title,
      String message,
      Color color,
      IconData icon,
      ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 16,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 400,
            minHeight: 280,
          ),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Icon with circle background
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 600),
                tween: Tween(begin: 0.0, end: 1.0),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.15),
                        border: Border.all(
                          color: color.withOpacity(0.3),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 50,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 16),

              // Divider
              Container(
                width: 60,
                height: 3,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 20),

              // Message
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: color.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.shortestSide >= 600;
    final scannerSize = isTablet ? 280.0 : size.width * 0.65;
    final overlaySize = scannerSize + 20;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColour.archaeologyColor,
        elevation: 0,
        title: Text(
          'CeTMS Scanner',
          style: TextStyle(
            color: AppColour.whiteColor,
            letterSpacing: 0.5,
            fontSize: isTablet ? 24 : 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColour.whiteColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          // Full screen scanner
          MobileScanner(
            controller: cameraController,
            onDetect: _handleBarcode,
          ),

          // Dark overlay
          Container(
            color: Colors.black.withOpacity(0.6),
          ),

          // Transparent scanner area
          Center(
            child: Container(
              height: scannerSize,
              width: scannerSize,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isProcessing
                      ? Colors.orange
                      : _scannerActive
                      ? Colors.blue.withOpacity(0.8)
                      : Colors.green,
                  width: 2,
                ),
              ),
            ),
          ),

          // Animated corner brackets
          Center(
            child: SizedBox(
              height: overlaySize,
              width: overlaySize,
              child: Stack(
                children: [
                  _buildCornerBracket(Alignment.topLeft),
                  _buildCornerBracket(Alignment.topRight),
                  _buildCornerBracket(Alignment.bottomLeft),
                  _buildCornerBracket(Alignment.bottomRight),
                ],
              ),
            ),
          ),

          // Scanning line animation
          if (_scannerActive && !_isProcessing)
            Center(
              child: SizedBox(
                height: scannerSize,
                width: scannerSize,
                child: _ScanningLine(),
              ),
            ),

          // Instructions at the top
          Positioned(
            top: isTablet ? 80 : 60,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Position QR Code in Frame",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 22 : 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Ticket will be verified automatically",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: isTablet ? 16 : 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Status and scanned value at bottom
          Positioned(
            bottom: isTablet ? 60 : 40,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _isProcessing
                        ? Colors.orange.withOpacity(0.9)
                        : _scannerActive
                        ? Colors.blue.withOpacity(0.9)
                        : Colors.green.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: (_isProcessing
                            ? Colors.orange
                            : _scannerActive
                            ? Colors.blue
                            : Colors.green).withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isProcessing)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        Icon(
                          _scannerActive ? Icons.qr_code_scanner : Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _statusMessage,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 16 : 14,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Scanned value display
                if (_barcode != null && _isProcessing)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Verifying Ticket:',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _barcode?.displayValue ?? 'No value',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 16 : 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Flashlight toggle (top right)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  _isTorchOn ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                ),
                onPressed: () async {
                  await cameraController.toggleTorch();
                  setState(() {
                    _isTorchOn = !_isTorchOn;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCornerBracket(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border(
            top: alignment == Alignment.topLeft || alignment == Alignment.topRight
                ? const BorderSide(color: Colors.blue, width: 4)
                : BorderSide.none,
            bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
                ? const BorderSide(color: Colors.blue, width: 4)
                : BorderSide.none,
            left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
                ? const BorderSide(color: Colors.blue, width: 4)
                : BorderSide.none,
            right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
                ? const BorderSide(color: Colors.blue, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

// Animated scanning line
class _ScanningLine extends StatefulWidget {
  @override
  State<_ScanningLine> createState() => _ScanningLineState();
}

class _ScanningLineState extends State<_ScanningLine> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Align(
          alignment: Alignment(0, -1 + (_controller.value * 2)),
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.blue,
                  Colors.blue,
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
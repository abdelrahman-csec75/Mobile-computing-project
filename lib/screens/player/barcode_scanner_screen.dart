import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../utils/app_theme.dart';
import '../../widgets/app_scaffold.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  late final AnimationController _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  bool _codeFound = false;
  String? _errorMessage;

  @override
  void dispose() {
    _scannerController.dispose();
    _line.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_codeFound) return;

    final code = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .firstWhere(
          (value) => value != null && value.isNotEmpty,
          orElse: () => null,
        );
    if (code == null) return;

    _codeFound = true;
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    const frame = 240.0;

    return AppScaffold(
      title: 'Scan barcode',
      showBack: true,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF111A26),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Center(
                  child: Container(
                    width: frame,
                    height: frame,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.ball, width: 3),
                    ),
                    child: Stack(
                      children: [
                        MobileScanner(
                          controller: _scannerController,
                          onDetect: _handleBarcode,
                          onDetectError: (error, _) {
                            if (!mounted) return;
                            setState(() {
                              _errorMessage = 'Unable to scan: $error';
                            });
                          },
                        ),
                        AnimatedBuilder(
                          animation: _line,
                          builder: (_, _) => Stack(
                            children: [
                              Positioned(
                                left: 14,
                                right: 14,
                                top: 14 + (frame - 34) * _line.value,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: AppTheme.ball,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Point the camera at the equipment barcode',
              style: TextStyle(
                color: _errorMessage == null ? AppTheme.muted : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.close),
              label: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

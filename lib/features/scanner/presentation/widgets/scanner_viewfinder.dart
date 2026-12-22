import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';

/// Viseur caméra temps réel avec détection de QR code (`mobile_scanner`).
class ScannerViewfinder extends StatefulWidget {
  final ValueChanged<String> onCodeDetected;
  final String? label;

  const ScannerViewfinder({
    super.key,
    required this.onCodeDetected,
    this.label,
  });

  @override
  State<ScannerViewfinder> createState() => _ScannerViewfinderState();
}

class _ScannerViewfinderState extends State<ScannerViewfinder> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode, BarcodeFormat.all],
  );
  bool _hasDetected = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBarcodeCapture(BarcodeCapture capture) {
    if (_hasDetected) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _hasDetected = true;
        _controller.stop();
        widget.onCodeDetected(raw);
        return;
      }
    }
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (mounted) {
      setState(() => _torchOn = !_torchOn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.radiusHero),
      child: Container(
        height: AppConstants.viewfinderHeight,
        color: AppColors.viewfinderBg,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: MobileScanner(
                controller: _controller,
                fit: BoxFit.cover,
                onDetect: _handleBarcodeCapture,
                errorBuilder: (context, error, child) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingXl,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            color: AppColors.viewfinderLabel,
                            size: 32,
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            error.errorCode ==
                                    MobileScannerErrorCode.permissionDenied
                                ? 'scanner.camera_permission_denied'.tr()
                                : 'scanner.camera_unavailable'.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.viewfinderLabel,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Cadre de visée QR
            IgnorePointer(
              child: Container(
                width: AppConstants.viewfinderFrameSize,
                height: AppConstants.viewfinderFrameSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusViewfinderFrame,
                  ),
                  border: Border.all(
                    color: AppColors.viewfinderFrame,
                    width: 2.5,
                  ),
                ),
              ),
            ),
            // Bouton lampe torche en haut à droite
            Positioned(
              top: AppConstants.spacingMd,
              right: AppConstants.spacingMd,
              child: Material(
                color: AppColors.viewfinderBg.withValues(alpha: 0.55),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _toggleTorch,
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      _torchOn ? Icons.flash_on : Icons.flash_off,
                      color: _torchOn ? AppColors.orange : AppColors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            // Libellé bas
            Positioned(
              bottom: AppConstants.spacingMd,
              left: AppConstants.spacingLg,
              right: AppConstants.spacingLg,
              child: IgnorePointer(
                child: Text(
                  widget.label ?? 'scanner.viewfinder_hint'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.viewfinderLabel,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

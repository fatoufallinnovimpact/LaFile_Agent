import 'dart:io';
import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/widgets/big_button.dart';

/// Caméra intégrée dans l'application pour photographier une marchandise
/// sans quitter l'activité Android (évite tout redémarrage de l'app).
class GoodsCameraPage extends StatefulWidget {
  const GoodsCameraPage({super.key});

  @override
  State<GoodsCameraPage> createState() => _GoodsCameraPageState();
}

class _GoodsCameraPageState extends State<GoodsCameraPage> {
  CameraController? _controller;
  bool _isInitializing = true;
  bool _isCapturing = false;
  bool _flashOn = false;
  String? _error;
  String? _capturedPath;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _isInitializing = false;
            _error = 'goods.camera_error'.tr();
          });
        }
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final ctrl = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await ctrl.initialize();
      await ctrl.setFlashMode(FlashMode.off);

      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _isInitializing = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _error = 'goods.camera_error'.tr();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    final next = !_flashOn;
    try {
      await ctrl.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashOn = next);
    } catch (_) {
      // Certains appareils n'ont pas de flash
    }
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final file = await ctrl.takePicture();
      if (_flashOn) {
        await ctrl.setFlashMode(FlashMode.off);
      }
      if (!mounted) return;
      setState(() {
        _capturedPath = file.path;
        _flashOn = false;
        _isCapturing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;

    if (_capturedPath != null) {
      return Scaffold(
        backgroundColor: AppColors.black,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppConstants.radiusHero),
                    child: Image.file(
                      File(_capturedPath!),
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingLg,
                  AppConstants.spacingSm,
                  AppConstants.spacingLg,
                  AppConstants.spacingXl,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: BigButton(
                        label: 'goods.retake_photo'.tr(),
                        variant: BigButtonVariant.secondary,
                        onPressed: () => setState(() => _capturedPath = null),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: BigButton(
                        label: 'goods.use_photo'.tr(),
                        variant: BigButtonVariant.orange,
                        onPressed: () =>
                            Navigator.of(context).pop(_capturedPath),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_isInitializing)
            const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            )
          else if (_error != null || _controller == null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingXl),
                child: Text(
                  _error ?? 'goods.camera_error'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.white, fontSize: 15),
                ),
              ),
            )
          else
            Center(child: CameraPreview(_controller!)),

          // Barre haute (Fermer + Flash)
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLg,
                  vertical: AppConstants.spacingMd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircleCamButton(
                      icon: Icons.close,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    if (_controller != null && _error == null)
                      _CircleCamButton(
                        icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                        iconColor: _flashOn ? AppColors.orange : AppColors.white,
                        onTap: _toggleFlash,
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Déclencheur photo en bas
          if (_controller != null && _error == null)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: GestureDetector(
                    onTap: _isCapturing ? null : _capture,
                    child: Container(
                      width: 76,
                      height: 76,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 4),
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: _isCapturing
                            ? const Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.navy,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleCamButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleCamButton({
    required this.icon,
    this.iconColor = AppColors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.black.withValues(alpha: 0.5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

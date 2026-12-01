import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_icons.dart';
import '../../models/photo_crop.dart';
import '../../theme/app_theme.dart';
import '../../utils/court_photo_encoder.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_info_notice.dart';
import '../../widgets/app_sticky_bottom_bar.dart';

/// Hasil layar Sesuaikan Foto
class CroppedPhoto {
  final Uint8List bytes;
  final PhotoCrop crop;

  const CroppedPhoto({required this.bytes, required this.crop});
}

/// Layar Sesuaikan Foto: kotak berasio tetap digeser dan diubah ukurannya
/// di atas foto utuh.
class AdminPhotoCropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final PhotoCrop? initialCrop;

  const AdminPhotoCropScreen({
    super.key,
    required this.imageBytes,
    this.initialCrop,
  });

  @override
  State<AdminPhotoCropScreen> createState() => _AdminPhotoCropScreenState();
}

class _AdminPhotoCropScreenState extends State<AdminPhotoCropScreen> {
  final CropController _controller = CropController();

  /// Posisi foto di layar, dipakai untuk menghitung posisi relatif kotak
  Rect? _imageRect;
  PhotoCrop? _crop;
  bool _isReady = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _crop = widget.initialCrop;
  }

  /// Posisi awal kotak: posisi terakhir, atau kotak terbesar di tengah foto
  Rect _buildInitialRect(Rect viewportRect, Rect imageRect) {
    _imageRect = imageRect;

    final crop = _crop;
    if (crop != null) {
      return Rect.fromLTWH(
        imageRect.left + crop.x * imageRect.width,
        imageRect.top + crop.y * imageRect.height,
        crop.width * imageRect.width,
        crop.height * imageRect.height,
      );
    }

    var width = imageRect.width;
    var height = width / AppConstants.courtPhotoAspectRatio;
    if (height > imageRect.height) {
      height = imageRect.height;
      width = height * AppConstants.courtPhotoAspectRatio;
    }

    return Rect.fromCenter(
      center: imageRect.center,
      width: width,
      height: height,
    );
  }

  void _onMoved(Rect cropRect, Rect _) {
    final image = _imageRect;
    if (image == null) return;

    final x = ((cropRect.left - image.left) / image.width).clamp(0.0, 1.0);
    final y = ((cropRect.top - image.top) / image.height).clamp(0.0, 1.0);

    _crop = PhotoCrop(
      x: x,
      y: y,
      width: (cropRect.width / image.width).clamp(0.0, 1.0 - x),
      height: (cropRect.height / image.height).clamp(0.0, 1.0 - y),
    );
  }

  void _confirm() {
    setState(() => _isProcessing = true);
    _controller.crop();
  }

  Future<void> _onCropped(CropResult result) async {
    try {
      switch (result) {
        case CropSuccess(:final croppedImage):
          final bytes = await compute(encodeCourtPhoto, croppedImage);
          if (!mounted) return;
          Navigator.of(context).pop(
            CroppedPhoto(bytes: bytes, crop: _crop!),
          );
        case CropFailure(:final cause):
          throw cause;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: AppInfoNotice(
            message: 'Gagal menyesuaikan foto. Silakan coba lagi.',
            iconPath: AppIcons.circleAlert,
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return PopScope(
      canPop: !_isProcessing,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingXLarge,
                  vertical: AppTheme.paddingSmall,
                ),
                child: AppHeader(
                  title: 'Sesuaikan Foto',
                  showBackButton: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingXLarge,
                ),
                child: Text(
                  'Geser kotak, atau tarik titik sudut untuk mengubah ukuran.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.paddingXLarge),
                  child: AbsorbPointer(
                    absorbing: _isProcessing,
                    child: Crop(
                      image: widget.imageBytes,
                      controller: _controller,
                      aspectRatio: AppConstants.courtPhotoAspectRatio,
                      initialRectBuilder: InitialRectBuilder.withBuilder(
                        _buildInitialRect,
                      ),
                      onMoved: _onMoved,
                      onCropped: _onCropped,
                      onStatusChanged: (status) {
                        if (status == CropStatus.ready && !_isReady) {
                          setState(() => _isReady = true);
                        }
                      },
                      baseColor: theme.scaffoldBackgroundColor,
                      clipBehavior: Clip.none,
                      cornerDotBuilder: (size, alignment) =>
                          DotControl(color: colors.brandPrimary),
                      progressIndicator: const CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
              AppStickyBottomBar(
                child: AppButton(
                  label: _isProcessing ? 'Memproses...' : 'Pakai Foto',
                  leadingIconPath: AppIcons.check,
                  onPressed: _isReady && !_isProcessing ? _confirm : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/buttons/button_3d.dart';

/// "Photo puzzle": take a picture with the camera (or pick one from the
/// gallery) and play it. The photo is copied into the app's private storage
/// ("My Photos") and never leaves the phone.
class PhotoPuzzle {
  PhotoPuzzle._();

  /// True while the camera / gallery is open (ignores repeated taps).
  static final ValueNotifier<bool> busy = ValueNotifier(false);

  /// Asks camera or gallery, gets the photo, saves it to My Photos and opens
  /// the size choice for it.
  static Future<void> start(BuildContext context) async {
    if (busy.value) return;
    final source = await _askSource(context);
    if (source == null || !context.mounted) return;
    busy.value = true;
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 3000,
        maxHeight: 3000,
        imageQuality: 92,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (file == null) return; // cancelled in the camera / gallery
      final pic = await app.catalog.addPhoto(file.path);
      if (context.mounted) await AppRoutes.sizeSelect(context, pic);
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      final denied = e.code.contains('access_denied') || e.code.contains('permission');
      await showGameMessage(
        context,
        title: denied ? 'Camera not allowed' : 'Could not get photo',
        message: denied
            ? 'Please allow the camera for Jigsaw Puzzle Classic 2D in your phone settings, then try again.'
            : 'Something went wrong while getting the photo. Please try again.',
        icon: Icons.no_photography_rounded,
        color: AppColors.red,
      );
    } catch (_) {
      if (context.mounted) {
        await showGameMessage(
          context,
          title: 'Could not get photo',
          message: 'That photo could not be opened. Please try another one.',
          icon: Icons.broken_image_rounded,
          color: AppColors.red,
        );
      }
    } finally {
      busy.value = false;
    }
  }

  static Future<ImageSource?> _askSource(BuildContext context) {
    return showDialog<ImageSource>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => GamePopup(
        icon: Icons.photo_camera_rounded,
        iconColor: AppColors.pink,
        title: 'Photo Puzzle',
        children: [
          popupText('Take a new photo or choose one from your gallery, then play it as a puzzle.'),
          const SizedBox(height: 4),
          Text(
            'Your photos stay on this phone.',
            textAlign: TextAlign.center,
            style: AppText.body(13, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 18),
          Button3D(
            label: 'TAKE PHOTO',
            icon: Icons.photo_camera_rounded,
            color: AppColors.green,
            height: 60,
            width: double.infinity,
            onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
          ),
          const SizedBox(height: 12),
          Button3D(
            label: 'FROM GALLERY',
            icon: Icons.photo_library_rounded,
            color: AppColors.blue,
            height: 56,
            width: double.infinity,
            onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
          ),
          const SizedBox(height: 12),
          Button3D(
            label: 'CANCEL',
            icon: Icons.close_rounded,
            color: const Color(0xFF7A72B8),
            height: 46,
            width: double.infinity,
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}

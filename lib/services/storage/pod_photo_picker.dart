import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class PodPhotoPicker {
  static const double _photoMaxSide = 1920;
  static const int _photoQuality = 85;

  final ImagePicker _picker = new ImagePicker();

  Future<String?> captureCameraPhoto() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _photoMaxSide,
      maxHeight: _photoMaxSide,
      imageQuality: _photoQuality,
      requestFullMetadata: false,
    );

    return photo?.path;
  }
}

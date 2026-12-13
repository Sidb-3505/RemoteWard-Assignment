import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:user_feedback_app/data/models/media_item.dart';

enum MediaPickOption { cameraPhoto, galleryImages, galleryVideo, cameraVideo }

class MediaPickerService {
  final ImagePicker _picker = ImagePicker();

  Future<List<MediaItem>> pick(MediaPickOption option) async {
    switch (option) {
      case MediaPickOption.cameraPhoto:
        final f = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
        return f == null ? [] : [_toItem(f.path, MediaType.image)];
      case MediaPickOption.galleryImages:
        final files = await _picker.pickMultiImage(imageQuality: 85);
        return files.map((f) => _toItem(f.path, MediaType.image)).toList();
      case MediaPickOption.galleryVideo:
        final f = await _picker.pickVideo(source: ImageSource.gallery);
        return f == null ? [] : [_toItem(f.path, MediaType.video)];
      case MediaPickOption.cameraVideo:
        final f = await _picker.pickVideo(
          source: ImageSource.camera,
          maxDuration: const Duration(minutes: 2),
        );
        return f == null ? [] : [_toItem(f.path, MediaType.video)];
    }
  }

  MediaItem _toItem(String path, MediaType type) =>
      MediaItem(fileName: p.basename(path), type: type, localPath: path);
}

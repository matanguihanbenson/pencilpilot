import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Picks one photo for the outline studio. The same shape as `CameraPort`
/// (D-035): the screen depends on this interface, so a widget test never touches
/// a platform channel and the picker can be replaced without touching the UI.
abstract interface class PhotoPickerPort {
  /// The chosen photo's bytes, or null when the user backed out.
  Future<Uint8List?> pickPhoto();
}

/// Overridden with a fake in tests.
final photoPickerProvider = Provider<PhotoPickerPort>((ref) => PluginPhotoPicker());

/// The one adapter over the photo picker. The picker runs inside the app's own
/// process and hands back a file; the photo is read into memory and never
/// uploaded.
class PluginPhotoPicker implements PhotoPickerPort {
  PluginPhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      // A guide is traced at arm's length, so a large photo buys nothing and
      // costs memory on the conversion.
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 92,
    );
    return file?.readAsBytes();
  }
}

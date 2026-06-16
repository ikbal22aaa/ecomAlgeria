import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class UploadService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage(dynamic file, {String folder = 'products'}) async {
    String fileName;
    if (file is XFile) {
      fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    } else if (file is File) {
      fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    } else {
      throw Exception('Unsupported file type');
    }
    final ref = _storage.ref().child('$folder/$fileName');
    if (file is XFile) {
      await ref.putData(await file.readAsBytes());
    } else {
      await ref.putFile(file as File);
    }
    return await ref.getDownloadURL();
  }
}

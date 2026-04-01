import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  Future<String> uploadImage({
    required Uint8List bytes,
    required String fileName,
    required String folderName,
  }) async {
    try {
      final ref = _storage.ref().child('$folderName/$fileName');
      
      final uploadTask = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Erro ao fazer upload da imagem em $folderName: $e');
    }
  }

  // Mantido para retrocompatibilidade curta ou conveniência
  Future<String> uploadPerfumeImage(Uint8List bytes, String fileName) =>
      uploadImage(bytes: bytes, fileName: fileName, folderName: 'perfumes');

}

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

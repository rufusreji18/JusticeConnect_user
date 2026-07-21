import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class StorageService {
  final SupabaseClient _client = SupabaseService().client;

  Future<String?> uploadFile({
    required String bucketName,
    required String folder,
    required File file,
    required String fileName,
  }) async {
    try {
      final path = '$folder/$fileName';
      await _client.storage.from(bucketName).upload(
        path,
        file,
        fileOptions: const FileOptions(upsert: true),
      );
      
      return _client.storage.from(bucketName).getPublicUrl(path);
    } catch (e) {
      print('Storage Upload Error: $e');
      return null;
    }
  }

  Future<void> deleteFile({
    required String bucketName,
    required String path,
  }) async {
    try {
      await _client.storage.from(bucketName).remove([path]);
    } catch (e) {
      print('Storage Delete Error: $e');
    }
  }
}

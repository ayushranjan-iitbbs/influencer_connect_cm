import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../firebase_options.dart';

class ImageUploadHelper {
  ImageUploadHelper._();

  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickAndUploadImage(
      {required String storagePath}) async {
    if (FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance.signInAnonymously();
      } on FirebaseAuthException catch (e) {
        if (e.code != 'admin-restricted-operation') rethrow;
      }
    }

    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (file == null) return null;

    final metadata = SettableMetadata(contentType: 'image/jpeg');
    final configuredBucket =
        DefaultFirebaseOptions.currentPlatform.storageBucket;
    final buckets = <String>{
      if (configuredBucket != null && configuredBucket.isNotEmpty)
        configuredBucket,
      '${DefaultFirebaseOptions.currentPlatform.projectId}.appspot.com',
    }.toList();

    FirebaseException? lastError;
    for (final bucket in buckets) {
      final ref = FirebaseStorage.instanceFor(bucket: 'gs://$bucket')
          .ref()
          .child(storagePath);
      try {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          await ref.putData(bytes, metadata);
        } else {
          await ref.putFile(File(file.path), metadata);
        }
        return ref.getDownloadURL();
      } on FirebaseException catch (e) {
        if (e.code == 'unauthorized' || e.code == 'permission-denied') {
          throw FirebaseException(
            plugin: e.plugin,
            code: e.code,
            message:
                'Storage permission denied. Deploy storage.rules and ensure uploads to business-photos/ are allowed.',
          );
        }
        lastError = e;
        if (!_shouldRetryWithAnotherBucket(e)) {
          rethrow;
        }
      }
    }

    if (lastError != null) throw lastError;
    throw Exception('Image upload failed');
  }

  static bool _shouldRetryWithAnotherBucket(FirebaseException error) {
    final message = error.message?.toLowerCase() ?? '';
    return error.code == 'object-not-found' ||
        message.contains('object does not exist at location') ||
        message.contains('not found') ||
        message.contains('terminated the upload session');
  }
}

import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryHelper {
  static final cloudinary = CloudinaryPublic(
    'detmusas2',
    'pawnest_unsigned_preset',
    cache: false,
  );

  static Future<String?> uploadHostelImage(String filePath, {String folder = 'general'}) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          filePath,
          resourceType: CloudinaryResourceType.Image,
          // Organizing by folder helps management in the Cloudinary Console
          folder: 'pawnest_partners/$folder',
        ),
      );
      return response.secureUrl;
    } catch (e) {
      // It's helpful to print the error during development
      print("Cloudinary Upload Error: $e");
      return null;
    }
  }
}
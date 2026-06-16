import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'dszifueob';
  static const String uploadPreset = 'travel_booking_app';
  static const String apiKey = '516627886867338';
  static const String apiSecret = 'Q6K5iNzpynoU-11VNGLP_BHYLqY';

  final CloudinaryPublic _cloudinary;

  CloudinaryService() : _cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

  Future<String?> uploadImage(XFile file, String folder) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl;
    } catch (e) {
      print('Cloudinary Upload Error: $e');
      return null;
    }
  }
}

import '../../exports/export.dart';

class CloudinaryService {
  final Dio dio = Dio();

  final String cloudName = "deitgqfs8";
  final String uploadPreset = "Profile_Img";

  Future<String?> uploadImage(File imageFile) async {
    try {
      String url = "https://api.cloudinary.com/v1_1/$cloudName/image/upload";

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(imageFile.path),
        "upload_preset": uploadPreset,
      });

      final response = await dio.post(url, data: formData);

      if (response.statusCode == 200) {
        return response.data["secure_url"];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
